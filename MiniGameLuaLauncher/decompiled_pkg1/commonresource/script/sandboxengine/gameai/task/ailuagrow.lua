AILuaGrow = {}
AILuaGrow.iMutex = 8
AILuaGrow.m_pMobActor = nil
AILuaGrow.m_TickNum = 4
AILuaGrow.m_TickCount = 0
AILuaGrow.m_bPriority = 0
AILuaGrow.m_isRunning = false

function AILuaGrow:new(pActor, bPriority, tickNum, growTick, growId)
  local newclass = {}
  setmetatable(newclass, self)
  self.__index = self
  newclass.m_pMobActor = pActor
  newclass.m_bPriority = bPriority
  newclass.m_isRunning = false
  newclass.m_TickNum = tickNum
  newclass.m_TickCount = 0
  newclass.m_growTick = growTick
  newclass.m_growId = growId
  return newclass
end

function AILuaGrow:willRun()
  return self.m_pMobActor:getAge() > self.m_growTick
end

function AILuaGrow:continueRun()
  return self:willRun()
end

function AILuaGrow:isInterruptible()
  return true
end

function AILuaGrow:start()
end

function AILuaGrow:reset()
end

function AILuaGrow:update()
  local pos = self.m_pMobActor:getPosition()
  AIFunctionMgr:spawnActorEx(self.m_pMobActor, self.m_growId, pos.x, pos.y, pos.z)
  AIFunctionMgr:removeActor(self.m_pMobActor, self.m_pMobActor:getObjId())
end

function AILuaGrow:setMutexBits(iMutex)
  self.iMutex = iMutex
end

function AILuaGrow:getMutexBits()
  return self.iMutex
end

function AILuaGrow:canInterruptInteract()
  return true
end

function AILuaGrow:canInterruptedByInteract()
  return false
end

function AILuaGrow:getMotionType()
  return IDLE
end
