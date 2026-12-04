AILuaHideInBlock = {}
AILuaHideInBlock.iMutex = 0
AILuaHideInBlock.m_pMobActor = nil
AILuaHideInBlock.m_TickNum = 4
AILuaHideInBlock.m_TickCount = 0
AILuaHideInBlock.m_bPriority = 0
AILuaHideInBlock.m_isRunning = false
AILuaHideInBlock.m_BlockId = nil
AILuaHideInBlock.m_Range = 6
AILuaHideInBlock.m_TargetPos = nil
AILuaHideInBlock.m_AnimTick = 0

function AILuaHideInBlock:new(pActor, bPriority, tickNum, blockid, range)
  local newclass = {}
  setmetatable(newclass, self)
  self.__index = self
  newclass.m_pMobActor = pActor
  newclass.m_bPriority = bPriority
  newclass.m_TickNum = tickNum
  newclass.m_BlockId = blockid
  newclass.m_Range = range
  newclass.m_isRunning = false
  newclass.m_TargetPos = nil
  return newclass
end

function AILuaHideInBlock:willRun()
  if not self.m_pMobActor then
    return false
  end
  if self.m_pMobActor:getBeHurtTarget() then
    return false
  end
  if ActorComponentCallModule(self.m_pMobActor, "ToAttackTargetComponent", "hasTarget") then
    return false
  end
  local power = self.m_pMobActor:getWorld():getWeatherMgr():getSandDuststormPower(self.m_pMobActor:getLocoMotion():getPosition())
  local hour = WorldMgr:getHours()
  if (hour < 6 or 20 <= hour) and power <= 0 and self.m_pMobActor:getIsHideStatus() then
    self.m_pMobActor:setIsHideStatus(false)
    self.m_pMobActor:playAnim(SEQ_SCORPION_DIRLLOUT)
    ActorComponentCallModule(self.m_pMobActor, "SoundComponent", "playSound", "ent.3825.drill", 1, 1)
    ActorComponentCallModule(self.m_pMobActor, "EffectComponent", "stopBodyEffect", BODYFX_SCORPION_CONCEAL)
    if self.m_pMobActor:getBody() then
      self.m_pMobActor:getBody():show(true, true)
    end
    threadpool:delay(0.3, function()
      self.m_pMobActor:stopAnim(SEQ_SCORPION_DIRLLOUT)
    end)
    return false
  end
  if self.m_pMobActor:getIsHideStatus() then
    if self.m_pMobActor:getBody() then
      ActorComponentCallModule(self.m_pMobActor, "EffectComponent", "playBodyEffect", BODYFX_SCORPION_CONCEAL)
      self.m_pMobActor:getBody():show(false)
      self.m_pMobActor:getBody():setHPVisible(false)
    end
    return false
  end
  if 0 < power and not self.m_pMobActor:getIsHideStatus() then
    local pos = self.m_pMobActor:getLocoMotion():getPosition()
    local downx, downy, downz = CoordDivBlock(pos.x, pos.y, pos.z)
    local blockid = self.m_pMobActor:getWorld():getBlockID(downx, downy - 1, downz)
    for index, value in ipairs(self.m_BlockId) do
      if blockid == value then
        if self.m_TargetPos == nil then
          self.m_TargetPos = WCoord()
        end
        self.m_TargetPos.x = downx
        self.m_TargetPos.y = downy
        self.m_TargetPos.z = downz
        return true
      end
    end
    local ret = false
    local x, y, z = 0, 0, 0
    for index, value in ipairs(self.m_BlockId) do
      ret, x, y, z = ActorComponentCallModule(self.m_pMobActor, "FindComponent", "findNearestBlock", 0, 0, 0, value, self.m_Range)
      if ret then
        if self.m_TargetPos == nil then
          self.m_TargetPos = WCoord()
        end
        self.m_TargetPos.x = x
        self.m_TargetPos.y = y
        self.m_TargetPos.z = z
        ActorComponentCallModule(self.m_pMobActor, "ToAttackTargetComponent", "setTarget", nil)
        return true
      end
    end
  end
  local pos = self.m_pMobActor:getLocoMotion():getPosition()
  local downx, downy, downz = CoordDivBlock(pos.x, pos.y, pos.z)
  local blockid = self.m_pMobActor:getWorld():getBlockID(downx, downy - 1, downz)
  for index, value in ipairs(self.m_BlockId) do
    if blockid == value then
      if self.m_TargetPos == nil then
        self.m_TargetPos = WCoord()
      end
      self.m_TargetPos.x = downx
      self.m_TargetPos.y = downy
      self.m_TargetPos.z = downz
      return true
    end
  end
  local ret = false
  local x, y, z = 0, 0, 0
  for index, value in ipairs(self.m_BlockId) do
    ret, x, y, z = ActorComponentCallModule(self.m_pMobActor, "FindComponent", "findNearestBlock", 0, 0, 0, value, self.m_Range)
    if ret then
      if self.m_TargetPos == nil then
        self.m_TargetPos = WCoord()
      end
      self.m_TargetPos.x = x
      self.m_TargetPos.y = y
      self.m_TargetPos.z = z
      return true
    end
  end
  return false
end

function AILuaHideInBlock:continueRun()
  if self.m_pMobActor:getIsHideStatus() then
    return false
  end
  if self.m_TargetPos and self.m_pMobActor:getNavigator():noPath() then
    local disPos = self.m_pMobActor:getLocoMotion():getPosition() - BlockBottomCenter(self.m_TargetPos)
    local dist = disPos:length()
    if 200 < dist then
      return false
    end
  end
  return true
end

function AILuaHideInBlock:isInterruptible()
  return true
end

function AILuaHideInBlock:start()
  if self.m_pMobActor and self.m_TargetPos then
    local TargetPos = BlockBottomCenter(self.m_TargetPos)
    self.m_pMobActor:getNavigator():clearPathEntity()
    self.m_pMobActor:getNavigator():tryMoveTo(TargetPos.x, TargetPos.y, TargetPos.z, 1)
  end
end

function AILuaHideInBlock:reset()
end

function AILuaHideInBlock:update()
  local power = self.m_pMobActor:getWorld():getWeatherMgr():getSandDuststormPower(self.m_pMobActor:getLocoMotion():getPosition())
  local hour = WorldMgr:getHours()
  if (hour < 6 or 20 <= hour) and power <= 0 then
    return
  end
  if self.m_pMobActor and not self.m_pMobActor:getIsHideStatus() then
    local mobAttrib = self.m_pMobActor:getMobAttrib()
    if mobAttrib and 0 < mobAttrib:getBuffNum() and mobAttrib:HasBadBuff() then
      return
    end
    if self.m_TargetPos then
      local disPos = self.m_pMobActor:getLocoMotion():getPosition() - BlockBottomCenter(self.m_TargetPos)
      local dist = disPos:length()
      if dist <= 100 then
        self.m_TargetPos = nil
        self.m_pMobActor:playAnim(SEQ_SCORPION_HIDE)
        self.m_pMobActor:setIsHideStatus(true)
        ActorComponentCallModule(self.m_pMobActor, "ToAttackTargetComponent", "setTarget", nil)
        ActorComponentCallModule(self.m_pMobActor, "SoundComponent", "playSound", "ent.3825.drill", 1, 1)
        threadpool:delay(0.5, function()
          if self.m_pMobActor:getBody() then
            self.m_pMobActor:getBody():show(false)
            self.m_pMobActor:getBody():setHPVisible(false)
          end
          self.m_pMobActor:stopAnim(SEQ_SCORPION_HIDE)
        end)
        self.m_pMobActor:getNavigator():clearPathEntity()
        ActorComponentCallModule(self.m_pMobActor, "EffectComponent", "playBodyEffect", BODYFX_SCORPION_CONCEAL)
      end
    end
  end
end

function AILuaHideInBlock:setMutexBits(iMutex)
  self.iMutex = iMutex
end

function AILuaHideInBlock:getMutexBits()
  return self.iMutex
end

function AILuaHideInBlock:canInterruptInteract()
  return false
end

function AILuaHideInBlock:canInterruptedByInteract()
  return true
end

function AILuaHideInBlock:getMotionType()
  return IDLE
end
