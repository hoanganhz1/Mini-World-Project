AILuaAskFood = {}
AILuaAskFood.iMutex = 0
AILuaAskFood.m_pMobActor = nil
AILuaAskFood.m_TickNum = 4
AILuaAskFood.m_TickCount = 0
AILuaAskFood.m_bPriority = 0
AILuaAskFood.m_isRunning = false
AILuaAskFood.m_hungry = 0
AILuaAskFood.m_foodID = 0
AILuaAskFood.m_foodIcon = nil
AILuaAskFood.m_width = 0
AILuaAskFood.m_height = 0

function AILuaAskFood:new(pActor, bPriority, tickNum, hungry, foodID)
  local newclass = {}
  setmetatable(newclass, self)
  self.__index = self
  newclass.m_pMobActor = pActor
  newclass.m_bPriority = bPriority
  newclass.m_isRunning = false
  newclass.m_TickNum = tickNum
  newclass.m_TickCount = 0
  newclass.m_hungry = hungry
  newclass.m_foodID = foodID
  newclass.m_foodIcon = nil
  newclass.m_width = 0
  newclass.m_height = 0
  return newclass
end

function AILuaAskFood:willRun()
  local Food = self.m_pMobActor:getMobAttrib():getFood()
  if Food <= self.m_hungry then
    return true
  end
  return false
end

function AILuaAskFood:continueRun()
  return false
end

function AILuaAskFood:isInterruptible()
  return true
end

function AILuaAskFood:start()
  local u, v, r, g, b = 0, 0, 0, 0, 0
  self.m_foodIcon, u, v, self.m_width, self.m_height, r, g, b = GetItemIconMgr():getItemIcon(self.m_foodID, u, v, self.m_width, self.m_height, r, g, b)
  self.m_pMobActor:getBody():setNeedItemIcon(self.m_foodIcon, 1000, self.m_width, self.m_height)
  ActorComponentCallModule(self.m_pMobActor, "SoundComponent", "playSound", "ent." .. self.m_pMobActor:getDefID() .. ".hunger", 1, 1)
end

function AILuaAskFood:reset()
end

function AILuaAskFood:update()
end

function AILuaAskFood:setMutexBits(iMutex)
  self.iMutex = iMutex
end

function AILuaAskFood:getMutexBits()
  return self.iMutex
end

function AILuaAskFood:canInterruptInteract()
  return false
end

function AILuaAskFood:canInterruptedByInteract()
  return true
end

function AILuaAskFood:getMotionType()
  return IDLE
end
