AILuaLookIdle = {}
AILuaLookIdle.iMutex = 3
AILuaLookIdle.m_pMobActor = nil
AILuaLookIdle.m_TickNum = 4
AILuaLookIdle.m_TickCount = 0
AILuaLookIdle.m_bPriority = 0
AILuaLookIdle.m_isRunning = false
AILuaLookIdle.m_IdleTimer = 0
AILuaLookIdle.m_LookX = 0
AILuaLookIdle.m_LookZ = 0
AILuaLookIdle.m_Prob = 50

function AILuaLookIdle:new(pActor, bPriority, tickNum, prob)
  local newclass = {}
  setmetatable(newclass, self)
  self.__index = self
  newclass.m_pMobActor = pActor
  newclass.m_bPriority = bPriority
  newclass.m_TickNum = tickNum
  newclass.m_TickCount = 0
  newclass.m_Prob = prob
  newclass.m_isRunning = false
  return newclass
end

function AILuaLookIdle:willRun()
  return BlockUtil:GenRandomInt(self.m_Prob) == 0
end

function AILuaLookIdle:continueRun()
  return self.m_IdleTimer >= 0
end

function AILuaLookIdle:isInterruptible()
  return true
end

function AILuaLookIdle:start()
  self.m_IdleTimer = BlockUtil:GenRandomInt(20, 39)
  local x = 6.2831852 * BlockMaterialUtil:GenRandomFloat()
  self.m_LookX = math.cos(x) * 100
  self.m_LookZ = math.sin(x) * 100
end

function AILuaLookIdle:reset()
end

function AILuaLookIdle:update()
  self.m_IdleTimer = self.m_IdleTimer - 1
  local pos = self.m_pMobActor:getLocoMotion():getPosition()
  self.m_pMobActor:setLookAt(pos.x + self.m_LookX, pos.y + self.m_pMobActor:getEyeHeight(), pos.z + self.m_LookZ, 10, self.m_pMobActor:getVerticalFaceSpeed())
end

function AILuaLookIdle:setMutexBits(iMutex)
  self.iMutex = iMutex
end

function AILuaLookIdle:getMutexBits()
  return self.iMutex
end

function AILuaLookIdle:canInterruptInteract()
  return false
end

function AILuaLookIdle:canInterruptedByInteract()
  return true
end

function AILuaLookIdle:getMotionType()
  return LOOKIDLE
end
