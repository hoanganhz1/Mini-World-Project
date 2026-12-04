AILuaSpawnBombShip = {}
AILuaSpawnBombShip.iMutex = 0
AILuaSpawnBombShip.m_pMobActor = nil
AILuaSpawnBombShip.m_TickNum = 4
AILuaSpawnBombShip.m_TickCount = 0
AILuaSpawnBombShip.m_bPriority = 0
AILuaSpawnBombShip.m_isRunning = false
AILuaSpawnBombShip.m_LimitHpPercent = 0.2
AILuaSpawnBombShip.m_Number = 2
AILuaSpawnBombShip.m_CanSpawnAgainPercent = 0.5

function AILuaSpawnBombShip:new(pActor, bPriority, tickNum, LimitHpPercent, num, CanSpawnAgainPercent)
  local newclass = {}
  setmetatable(newclass, self)
  self.__index = self
  newclass.m_pMobActor = tolua.cast(pActor, "ActorPirateShip")
  newclass.m_bPriority = bPriority
  newclass.m_isRunning = false
  newclass.m_TickNum = tickNum
  newclass.m_TickCount = 0
  newclass.m_LimitHpPercent = LimitHpPercent
  newclass.m_Number = num
  newclass.m_CanSpawnAgainPercent = CanSpawnAgainPercent
  return newclass
end

function AILuaSpawnBombShip:willRun()
  local hppercent = self.m_pMobActor:getAttrib():getHP() / self.m_pMobActor:getAttrib():getMaxHP() * 100
  if hppercent >= self.m_CanSpawnAgainPercent then
    self.m_pMobActor.m_BombShipAlreadySpawn = false
  end
  if not self.m_pMobActor.m_BombShipAlreadySpawn and hppercent <= self.m_LimitHpPercent then
    return true
  end
  return false
end

function AILuaSpawnBombShip:continueRun()
  return false
end

function AILuaSpawnBombShip:isInterruptible()
  return true
end

function AILuaSpawnBombShip:start()
  self.m_pMobActor.m_BombShipAlreadySpawn = true
  local pos = self.m_pMobActor:getLocoMotion():getPosition()
  local target = ActorComponentCallModule(self.m_pMobActor, "ToAttackTargetComponent", "getTarget")
  local Yaw = math.rad((self.m_pMobActor:getLocoMotion().m_RotateYaw + 90) % 360)
  local offsetX = -math.sin(Yaw)
  local offsetZ = -math.cos(Yaw)
  local flag = -1
  for i = 1, self.m_Number do
    flag = flag * -1
    local mob = self.m_pMobActor:getWorld():getActorMgr():spawnMonsterEx(pos.x + offsetX * 100 * i * flag, pos.y, pos.z + offsetZ * 100 * i * flag, 3228)
    if mob then
      if target then
        ActorComponentCallModule(mob, "ToAttackTargetComponent", "setTarget", target)
      else
        local behurttarget = self.m_pMobActor:getBeHurtTarget()
        if behurttarget then
          ActorComponentCallModule(mob, "ToAttackTargetComponent", "setTarget", behurttarget)
        end
      end
    else
      i = i - 1
    end
  end
  self.m_CanSpawnAgain = false
end

function AILuaSpawnBombShip:reset()
end

function AILuaSpawnBombShip:update()
end

function AILuaSpawnBombShip:setMutexBits(iMutex)
  self.iMutex = iMutex
end

function AILuaSpawnBombShip:getMutexBits()
  return self.iMutex
end

function AILuaSpawnBombShip:canInterruptInteract()
  return false
end

function AILuaSpawnBombShip:canInterruptedByInteract()
  return true
end

function AILuaSpawnBombShip:getMotionType()
  return IDLE
end
