AILuaSitInSandStorm = {}
AILuaSitInSandStorm.iMutex = 3
AILuaSitInSandStorm.m_pMobActor = nil
AILuaSitInSandStorm.m_TickNum = 4
AILuaSitInSandStorm.m_TickCount = 0
AILuaSitInSandStorm.m_bPriority = 0
AILuaSitInSandStorm.m_isRunning = false

function AILuaSitInSandStorm:new(pActor, bPriority, tickNum)
  local newclass = {}
  setmetatable(newclass, self)
  self.__index = self
  newclass.iMutex = 5
  newclass.m_pMobActor = pActor
  newclass.m_bPriority = bPriority
  newclass.m_isRunning = false
  newclass.m_TickNum = tickNum
  newclass.m_TickCount = 0
  return newclass
end

function AILuaSitInSandStorm:willRun()
  local NowPos = self.m_pMobActor:getLocoMotion():getPosition()
  if self.m_pMobActor:getWorld():getWeatherMgr():getSandDuststormPower(NowPos) ~= 0 then
    local OwnerID = self.m_pMobActor:getMasterObjId()
    if OwnerID ~= 0 then
      local OwnerMob = self.m_pMobActor:getActorMgr():findMobByWID(OwnerID)
      if OwnerMob then
        local ownerBusiness = tolua.cast(OwnerMob, "ActorDesertBusInessMan")
        if ownerBusiness and not ownerBusiness:needAvoidStand() then
          return false
        end
      end
    end
    return true
  end
  return false
end

function AILuaSitInSandStorm:continueRun()
  return self:willRun()
end

function AILuaSitInSandStorm:isInterruptible()
  return true
end

function AILuaSitInSandStorm:start()
  local NowPos = self.m_pMobActor:getLocoMotion():getPosition()
  local dir = self.m_pMobActor:getWorld():getWeatherMgr():getSandDuststormDir(NowPos)
  self.m_pMobActor:getBody():rotateTo(90 * dir)
end

function AILuaSitInSandStorm:reset()
  self.m_pMobActor:setSitting(false)
  self.m_pMobActor:playAnim(0)
end

function AILuaSitInSandStorm:update()
  local NowPos = self.m_pMobActor:getLocoMotion():getPosition()
  local dir = self.m_pMobActor:getWorld():getWeatherMgr():getSandDuststormDir(NowPos)
  if dir * 90 == self.m_pMobActor:getLocoMotion().m_RotateYaw then
    self.m_pMobActor:getNavigator():clearPathEntity()
    self.m_pMobActor:setSitting(true)
  else
    self.m_pMobActor:getBody():rotateTo(90 * dir)
  end
end

function AILuaSitInSandStorm:setMutexBits(iMutex)
  self.iMutex = iMutex
end

function AILuaSitInSandStorm:getMutexBits()
  return self.iMutex
end

function AILuaSitInSandStorm:canInterruptInteract()
  return false
end

function AILuaSitInSandStorm:canInterruptedByInteract()
  return true
end

function AILuaSitInSandStorm:getMotionType()
  return IDLE
end
