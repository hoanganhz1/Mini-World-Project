AILuaTemplate = {}
AILuaTemplate.iMutex = 0
AILuaTemplate.m_pMobActor = nil
AILuaTemplate.m_TickNum = 4
AILuaTemplate.m_TickCount = 0
AILuaTemplate.m_bPriority = 0
AILuaTemplate.m_isRunning = false

function AILuaTemplate:new(pActor, bPriority, tickNum)
  local newclass = {}
  setmetatable(newclass, self)
  self.__index = self
  newclass.m_pMobActor = pActor
  newclass.m_bPriority = bPriority
  newclass.m_isRunning = false
  newclass.m_TickNum = tickNum
  newclass.m_TickCount = 0
  return newclass
end

function AILuaTemplate:willRun()
  return false
end

function AILuaTemplate:continueRun()
  return self:willRun()
end

function AILuaTemplate:isInterruptible()
  return true
end

function AILuaTemplate:start()
end

function AILuaTemplate:reset()
end

function AILuaTemplate:update()
end

function AILuaTemplate:setMutexBits(iMutex)
  self.iMutex = iMutex
end

function AILuaTemplate:getMutexBits()
  return self.iMutex
end

function AILuaTemplate:canInterruptInteract()
  return false
end

function AILuaTemplate:canInterruptedByInteract()
  return true
end

function AILuaTemplate:getMotionType()
  return IDLE
end
