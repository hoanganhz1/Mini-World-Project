AILuaShipWander = {}
AILuaShipWander.iMutex = 3
AILuaShipWander.m_pMobActor = nil
AILuaShipWander.m_TickNum = 4
AILuaShipWander.m_TickCount = 0
AILuaShipWander.m_bPriority = 0
AILuaShipWander.m_isRunning = false
AILuaShipWander.m_prop = 20
AILuaShipWander.m_ValidPos = nil
AILuaShipWander.m_dist = 0
AILuaShipWander.m_defId = 0
AILuaShipWander.m_openDissolove = false
local NPRMatTeamplatePath = "Materials/MiniGame/MaterialTemplate/Character_NPR/Character_NPR_Tranclucent.templatemat"
local DissolveTex = "Resources/minigame/ui/mobile/dissolvetex.png"

function AILuaShipWander:new(pActor, bPriority, tickNum, prop, dist)
  local newclass = {}
  setmetatable(newclass, self)
  self.__index = self
  newclass.m_pMobActor = pActor
  newclass.m_bPriority = bPriority
  newclass.m_isRunning = false
  newclass.m_TickNum = tickNum
  newclass.m_TickCount = 0
  newclass.m_prop = prop
  newclass.m_dist = dist
  newclass.m_ValidPos = WCoord()
  newclass.m_DelayTick = 0
  newclass.m_defId = pActor:getDefID()
  newclass.m_openDissolove = false
  return newclass
end

function AILuaShipWander:willRun()
  if self.m_DelayTick > 0 then
    self.m_DelayTick = self.m_DelayTick - 1
    return false
  end
  self.m_DelayTick = 5
  if BlockUtil:GenRandomInt(99) <= self.m_prop then
    local ret, x, y, z = self.m_pMobActor:getLocoMotion():findRandTargetBlock(0, 0, 0, self.m_dist / 100, 0, nil)
    self.m_ValidPos:setElement(x, y, z)
    return ret
  end
  return false
end

function AILuaShipWander:continueRun()
  if self.m_pMobActor:getNavigator():noPath() then
    return false
  end
  return true
end

function AILuaShipWander:isInterruptible()
  return true
end

function AILuaShipWander:start()
  self.m_pMobActor:getNavigator():tryMoveTo(self.m_ValidPos.x, self.m_ValidPos.y, self.m_ValidPos.z, 1, self.m_dist)
  if self:isVacantPirateShip(self.m_defId) and math.random(2) == 1 then
    local ship = tolua.cast(self.m_pMobActor, "ActorPirateShip")
    if ship then
      local comp = ship:GetComponentByName("DissolveComponent")
      if comp and ActorComponentCallModule(ship, "DissolveComponent", "openDissolve", true) then
        self.m_openDissolove = true
      end
    end
  end
end

function AILuaShipWander:reset()
  if self.m_openDissolove then
    self.m_openDissolove = false
    if self:isVacantPirateShip(self.m_defId) then
      local ship = tolua.cast(self.m_pMobActor, "ActorPirateShip")
      if ship then
        local comp = ship:GetComponentByName("DissolveComponent")
        if comp then
          ActorComponentCallModule(ship, "DissolveComponent", "openDissolve", false)
        end
      end
    end
  end
end

function AILuaShipWander:update()
end

function AILuaShipWander:setMutexBits(iMutex)
  self.iMutex = iMutex
end

function AILuaShipWander:getMutexBits()
  return self.iMutex
end

function AILuaShipWander:canInterruptInteract()
  return false
end

function AILuaShipWander:canInterruptedByInteract()
  return true
end

function AILuaShipWander:getMotionType()
  return IDLE
end

function AILuaShipWander:isVacantPirateShip(id)
  return id == 3269 or id == 3272 or id == 3273
end
