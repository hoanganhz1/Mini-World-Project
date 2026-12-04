AILuaPlayLookAround = {}
AILuaPlayLookAround.iMutex = 3
AILuaPlayLookAround.m_pMobActor = nil
AILuaPlayLookAround.m_TickNum = 4
AILuaPlayLookAround.m_TickCount = 0
AILuaPlayLookAround.m_bPriority = 0
AILuaPlayLookAround.m_isRunning = false
AILuaPlayLookAround.m_IdleTimer = 0
AILuaPlayLookAround.m_Prob = 50
AILuaPlayLookAround.m_WaitTime = 0
AILuaPlayLookAround.m_WaitTick = 0
AILuaPlayLookAround.m_playTime = 0

function AILuaPlayLookAround:new(pActor, bPriority, tickNum, prob, waitTime, playTime)
  local newclass = {}
  setmetatable(newclass, self)
  self.__index = self
  newclass.m_pMobActor = pActor
  newclass.m_bPriority = bPriority
  newclass.m_TickNum = tickNum
  newclass.m_TickCount = 0
  newclass.m_Prob = prob
  newclass.m_isRunning = false
  newclass.m_WaitTime = waitTime
  newclass.m_WaitTick = 0
  newclass.m_playTime = playTime
  return newclass
end

function AILuaPlayLookAround:willRun()
  if self.m_WaitTick ~= 0 and self.m_WaitTick + self.m_WaitTime > self.m_pMobActor:getAge() then
    return false
  end
  self.m_WaitTick = self.m_pMobActor:getAge()
  return BlockUtil:GenRandomInt(100) < self.m_Prob
end

function AILuaPlayLookAround:continueRun()
  return self.m_IdleTimer + self.m_playTime < self.m_pMobActor:getAge()
end

function AILuaPlayLookAround:isInterruptible()
  return true
end

function AILuaPlayLookAround:start()
  self.m_IdleTimer = self.m_pMobActor:getAge()
  self.m_pMobActor:playAnim(SEQ_SNOWHARE_LOOKAROUND)
end

function AILuaPlayLookAround:reset()
  self.m_pMobActor:stopAnim(SEQ_SNOWHARE_LOOKAROUND)
  self.m_pMobActor:getBody():setCurAnim(0, 0)
  self.m_pMobActor:getNavigator():clearPathEntity()
  self.m_WaitTick = self.m_pMobActor:getAge()
end

function AILuaPlayLookAround:update()
end

function AILuaPlayLookAround:setMutexBits(iMutex)
  self.iMutex = iMutex
end

function AILuaPlayLookAround:getMutexBits()
  return self.iMutex
end

function AILuaPlayLookAround:canInterruptInteract()
  return false
end

function AILuaPlayLookAround:canInterruptedByInteract()
  return true
end

function AILuaPlayLookAround:getMotionType()
  return LOOKIDLE
end
