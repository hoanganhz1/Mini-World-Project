AILuaFleeSun = {}
AILuaFleeSun.iMutex = 1
AILuaFleeSun.m_pMobActor = nil
AILuaFleeSun.m_TickNum = 1
AILuaFleeSun.m_TickCount = 0
AILuaFleeSun.m_bPriority = 0
AILuaFleeSun.m_isRunning = false
AILuaFleeSun.m_TargetPos = nil

function AILuaFleeSun:new(pActor, bPriority, tickNum)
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

function AILuaFleeSun:willRun()
  if not self.m_pMobActor then
    return false
  end
  if self.m_pMobActor:getIsHideStatus() then
    self.m_pMobActor:getNavigator():clearPathEntity()
    return false
  end
  local hour = WorldMgr:getHours()
  if hour < 6 or 20 <= hour then
    return false
  end
  if self.m_pMobActor:getBeHurtTarget() then
    return false
  end
  if ActorComponentCallModule(self.m_pMobActor, "ToAttackTargetComponent", "hasTarget") then
    return false
  end
  local pos = self.m_pMobActor:getLocoMotion():getPosition()
  if not self.m_pMobActor:getWorld():canBlockSeeTheSky(pos.x / BLOCK_SIZE, pos.y / BLOCK_SIZE, pos.z / BLOCK_SIZE) then
    return false
  end
  local center = self.m_pMobActor:getPosition()
  local posx, posy, posz = CoordDivBlock(center.x, center.y, center.z)
  for index = 1, 10 do
    local x = posx + BlockUtil:GenRandomInt(-10, 10)
    local y = posy + BlockUtil:GenRandomInt(-3, 3)
    local z = posz + BlockUtil:GenRandomInt(-10, 10)
    if not self.m_pMobActor:getWorld():canBlockSeeTheSky(x, y, z) then
      if self.m_TargetPos == nil then
        self.m_TargetPos = WCoord()
      end
      self.m_TargetPos.x = x
      self.m_TargetPos.y = y
      self.m_TargetPos.z = z
      local TargetPos = BlockBottomCenter(self.m_TargetPos)
      self.m_pMobActor:getNavigator():tryMoveTo(TargetPos.x, TargetPos.y, TargetPos.z, 1)
      return true
    end
  end
  return false
end

function AILuaFleeSun:continueRun()
  local hour = WorldMgr:getHours()
  if hour < 6 or 20 <= hour then
    return false
  end
  local ret = not self.m_pMobActor:getNavigator():noPath()
  return ret
end

function AILuaFleeSun:isInterruptible()
  return true
end

function AILuaFleeSun:start()
end

function AILuaFleeSun:reset()
end

function AILuaFleeSun:update()
end

function AILuaFleeSun:setMutexBits(iMutex)
  self.iMutex = iMutex
end

function AILuaFleeSun:getMutexBits()
  return self.iMutex
end

function AILuaFleeSun:canInterruptInteract()
  return false
end

function AILuaFleeSun:canInterruptedByInteract()
  return true
end

function AILuaFleeSun:getMotionType()
  return IDLE
end
