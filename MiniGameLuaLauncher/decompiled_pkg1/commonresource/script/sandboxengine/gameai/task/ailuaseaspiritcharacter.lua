AILuaSeaSpiritCharacter = {}
AILuaSeaSpiritCharacter.iMutex = 0
AILuaSeaSpiritCharacter.m_pMobActor = nil
AILuaSeaSpiritCharacter.m_TickNum = 4
AILuaSeaSpiritCharacter.m_TickCount = 0
AILuaSeaSpiritCharacter.m_bPriority = 0
AILuaSeaSpiritCharacter.m_isRunning = false
AILuaSeaSpiritCharacter.m_HPCD = 5
AILuaSeaSpiritCharacter.m_Recover = 2
AILuaSeaSpiritCharacter.m_Age = 0

function AILuaSeaSpiritCharacter:new(pActor, bPriority, tickNum, recover, cd)
  local newclass = {}
  setmetatable(newclass, self)
  self.__index = self
  newclass.m_pMobActor = pActor
  newclass.m_bPriority = bPriority
  newclass.m_isRunning = false
  newclass.m_TickNum = tickNum
  newclass.m_TickCount = 0
  newclass.m_Recover = recover
  newclass.m_HPCD = cd
  newclass.m_Age = pActor:getAge()
  local ActorSeaSpiritGuarding = tolua.cast(pActor, "ActorSeaSpiritGuarding")
  if ActorSeaSpiritGuarding then
    ActorSeaSpiritGuarding:setStopRecoverTime(cd * 20)
  end
  return newclass
end

function AILuaSeaSpiritCharacter:willRun()
  return true
end

function AILuaSeaSpiritCharacter:continueRun()
  return true
end

function AILuaSeaSpiritCharacter:isInterruptible()
  return false
end

function AILuaSeaSpiritCharacter:start()
end

function AILuaSeaSpiritCharacter:reset()
end

function AILuaSeaSpiritCharacter:update()
  if not self.m_pMobActor then
    return
  end
  local ActorSeaSpiritGuarding = tolua.cast(self.m_pMobActor, "ActorSeaSpiritGuarding")
  if not ActorSeaSpiritGuarding:isStopRecover() and self.m_pMobActor:getAge() - self.m_Age > 19 then
    self.m_Age = self.m_pMobActor:getAge()
    local ret, x, y, z = ActorComponentCallModule(self.m_pMobActor, "FindComponent", "findNearestBlock", 0, 0, 0, 3, 2)
    if ret == false then
      ret, x, y, z = ActorComponentCallModule(self.m_pMobActor, "FindComponent", "findNearestBlock", 0, 0, 0, 4, 2)
    end
    if ret and self.m_pMobActor:getAttrib() then
      self.m_pMobActor:getAttrib():addHP(self.m_Recover)
    end
  end
end

function AILuaSeaSpiritCharacter:setMutexBits(iMutex)
  self.iMutex = iMutex
end

function AILuaSeaSpiritCharacter:getMutexBits()
  return self.iMutex
end

function AILuaSeaSpiritCharacter:canInterruptInteract()
  return false
end

function AILuaSeaSpiritCharacter:canInterruptedByInteract()
  return true
end

function AILuaSeaSpiritCharacter:getMotionType()
  return IDLE
end
