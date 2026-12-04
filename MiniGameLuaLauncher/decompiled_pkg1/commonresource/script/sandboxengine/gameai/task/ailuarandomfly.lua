AILuaRandomFly = {}
AILuaRandomFly.iMutex = 3
AILuaRandomFly.m_pMobActor = nil
AILuaRandomFly.m_TickNum = 4
AILuaRandomFly.m_TickCount = 0
AILuaRandomFly.m_bPriority = 0
AILuaRandomFly.m_isRunning = false
AILuaRandomFly.m_TargetPos = nil
AILuaRandomFly.livingLocomotion = nil
AILuaRandomFly.m_minHeight = 300
AILuaRandomFly.m_maxHeight = 700
AILuaRandomFly.m_wind_minHeight = 800
AILuaRandomFly.m_wind_maxHeight = 1500
AILuaRandomFly.m_range = 7
AILuaRandomFly.m_Probability = 0
AILuaRandomFly.m_flyTick = 0
AILuaRandomFly.m_Dist = 800
AILuaRandomFly.m_Target = nil
AILuaRandomFly.m_randflytick = 10
AILuaRandomFly.m_soundTick = 0

function AILuaRandomFly:new(pActor, bPriority, tickNum, minHeight, maxHeight, range, Probability, flytick)
  local newclass = {}
  setmetatable(newclass, self)
  self.__index = self
  newclass.m_pMobActor = pActor
  newclass.m_bPriority = bPriority
  newclass.m_isRunning = false
  newclass.m_TickNum = tickNum
  newclass.m_TickCount = 0
  newclass.m_minHeight = minHeight * 100
  newclass.m_maxHeight = maxHeight * 100
  newclass.m_TargetPos = nil
  newclass.m_StopTime = 0
  newclass.m_range = range
  newclass.m_wind_minHeight = minHeight * 100
  newclass.m_wind_maxHeight = maxHeight * 100
  newclass.m_Probability = Probability
  newclass.m_randflytick = flytick
  newclass.m_delayTick = 0
  if pActor then
    newclass.livingLocomotion = tolua.cast(pActor:getLocoMotion(), "LivingLocoMotion")
  end
  return newclass
end

function AILuaRandomFly:willRun()
  local checkDelay = false
  if self.m_delayTick > 0 then
    local randN = math.random(1, 100)
    if randN < 100 then
      self.m_delayTick = 0
      checkDelay = true
    else
      self.m_delayTick = self.m_delayTick - 1
      return false
    end
  end
  local randNum = math.random(1, 100)
  if checkDelay == true and randNum > self.m_Probability then
    return false
  end
  local ret, x, y, z = self.m_pMobActor:getLocoMotion():findRandTargetBlock(0, 0, 0, self.m_range, 20, nil)
  if ret then
    self.m_Target = nil
    self.m_TargetPos = WCoord()
    self.m_TargetPos.x = x
    self.m_TargetPos.y = y
    self.m_TargetPos.z = z
    local x_1, y_1, z_1 = CoordDivBlock(x, y, z)
    local topHeight = self.m_pMobActor:getWorld():getTopHeight(x_1, z_1) * BLOCK_SIZE
    local maxHeight = self.m_maxHeight
    local minHeight = self.m_minHeight
    if y > topHeight + maxHeight or y < topHeight + minHeight then
      self.m_TargetPos.y = topHeight + (self.m_minHeight + self.m_maxHeight) / 2
    end
    self.m_flyTick = self.m_randflytick
    self.livingLocomotion.m_HasTarget = true
    self.m_soundTick = 0
    self.livingLocomotion.m_MoveTarget.x = self.m_TargetPos.x
    self.livingLocomotion.m_MoveTarget.y = self.m_TargetPos.y
    self.livingLocomotion.m_MoveTarget.z = self.m_TargetPos.z
    self.livingLocomotion:setBehaviorOn(2048)
    self.m_pMobActor:playAnimById(100101)
  end
  return true
end

function AILuaRandomFly:continueRun()
  if self.m_TargetPos then
    local disPos = self.m_pMobActor:getLocoMotion():getPosition() - self.m_TargetPos
    if self.m_Target then
      self.m_TargetPos = self.m_Target:getLocoMotion():getPosition()
      disPos = self.m_pMobActor:getLocoMotion():getPosition() - self.m_TargetPos
      self.livingLocomotion.m_MoveTarget.x = self.m_TargetPos.x
      self.livingLocomotion.m_MoveTarget.y = self.m_TargetPos.y
      self.livingLocomotion.m_MoveTarget.z = self.m_TargetPos.z
    end
    local dist = disPos:length()
    if dist < 50 and self.m_Target == nil then
      self.m_delayTick = 5
      return false
    end
  end
  if self.m_flyTick == 0 then
    self.m_delayTick = 5
    return false
  end
  return true
end

function AILuaRandomFly:isInterruptible()
  return true
end

function AILuaRandomFly:start()
end

function AILuaRandomFly:reset()
end

function AILuaRandomFly:update()
  if self.m_flyTick > 0 then
    local pos = self.m_pMobActor:getLocoMotion():getPosition()
    local dist_y = pos.y - self.m_TargetPos.y
    if 300 < dist_y and self.m_pMobActor:getBody():getNowPlaySeqID() ~= 100111 then
      self.m_pMobActor:playAnimById(100111)
    elseif self.m_pMobActor:getBody():getNowPlaySeqID() == 100111 and dist_y < 100 then
      self.m_pMobActor:playAnimById(100101)
    elseif self.m_pMobActor:getBody():getNowPlaySeqID() == 100111 and 100 < dist_y then
      if self.m_pMobActor:getBody():getNowPlaySeqID() ~= 100111 then
        self.m_pMobActor:playAnimById(100111)
      end
    elseif self.m_pMobActor:getBody():getNowPlaySeqID() ~= 100101 then
      self.m_pMobActor:playAnimById(100101)
    end
    local num_t = math.random(1, 100)
    if num_t < 50 and self.m_soundTick == 0 and self.m_pMobActor:getBody():getNowPlaySeqID() == 100101 then
      self.m_soundTick = 50
      local num = math.random(1, 3)
      ActorComponentCallModule(self.m_pMobActor, "SoundComponent", "playSound", "ent.3622.fly" .. tostring(num), 1, 1)
    end
    self.m_flyTick = self.m_flyTick - 1
    if dist_y < 100 and self.m_flyTick > 0 then
      self.m_flyTick = 0
      self.m_soundTick = 0
    end
  end
  if 0 < self.m_soundTick then
    self.m_soundTick = self.m_soundTick - 1
  end
end

function AILuaRandomFly:setMutexBits(iMutex)
  self.iMutex = iMutex
end

function AILuaRandomFly:getMutexBits()
  return self.iMutex
end

function AILuaRandomFly:canInterruptInteract()
  return false
end

function AILuaRandomFly:canInterruptedByInteract()
  return true
end

function AILuaRandomFly:getMotionType()
  return IDLE
end
