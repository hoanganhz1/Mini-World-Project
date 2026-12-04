AILuaBirdRest = {}
AILuaBirdRest.iMutex = 3
AILuaBirdRest.m_pMobActor = nil
AILuaBirdRest.m_TickNum = 4
AILuaBirdRest.m_TickCount = 0
AILuaBirdRest.m_bPriority = 0
AILuaBirdRest.m_isRunning = false
AILuaBirdRest.m_DelayTick = 5
AILuaBirdRest.m_BlockIds = {}
AILuaBirdRest.m_Probability = 0
AILuaBirdRest.m_TargetPos = WCoord()
AILuaBirdRest.m_Stopflag = false
AILuaBirdRest.livingLocomotion = nil
AILuaBirdRest.m_landPoints = {
  {-10, 0},
  {-5, 5},
  {0, 10},
  {5, 5},
  {10, 0},
  {5, -5},
  {0, -10},
  {-5, -5},
  {0, 0}
}
AILuaBirdRest.m_getRestTick = 0
AILuaBirdRest.m_motions = {
  100903,
  100904,
  100905
}
AILuaBirdRest.m_motionTick = 0
AILuaBirdRest.m_Hp = 100
AILuaBirdRest.m_SoundTick = 0

function AILuaBirdRest:new(pActor, bPriority, tickNum, probability)
  local newclass = {}
  setmetatable(newclass, self)
  self.__index = self
  newclass.m_pMobActor = pActor
  newclass.m_bPriority = bPriority
  newclass.m_isRunning = false
  newclass.m_TickNum = tickNum
  newclass.m_TickCount = 0
  newclass.m_DelayTick = 0
  newclass.m_landPoints = {
    {-10, 0},
    {-5, 5},
    {0, 10},
    {5, 5},
    {10, 0},
    {5, -5},
    {0, -10},
    {-5, -5},
    {0, 0}
  }
  newclass.m_BlockIds = {
    15,
    16,
    123,
    132,
    415,
    1059,
    584,
    3,
    4,
    11,
    12,
    13,
    14,
    5,
    6,
    0,
    1200
  }
  newclass.m_Probability = probability
  newclass.m_TargetPos = WCoord()
  newclass.m_StopTime = 0
  newclass.m_DelayRestTick = 0
  newclass.m_Hp = pActor:getAttrib():getHP()
  if pActor then
    newclass.livingLocomotion = tolua.cast(pActor:getLocoMotion(), "LivingLocoMotion")
  end
  return newclass
end

function AILuaBirdRest:IsInTable(value)
  for k, v in ipairs(self.m_BlockIds) do
    if v == value then
      return true
    end
  end
  return false
end

function AILuaBirdRest:willRun()
  local checkDelay = false
  if self.m_DelayRestTick > 0 then
    local randN = math.random(1, 100)
    if randN < 5 then
      self.m_DelayRestTick = 0
      checkDelay = true
    else
      self.m_DelayRestTick = self.m_DelayRestTick - 1
      return false
    end
  end
  local randNum = math.random(1, 100)
  if checkDelay == true and randNum > self.m_Probability then
    return false
  end
  local pos = self.m_pMobActor:getLocoMotion():getPosition()
  local tmp = false
  for i = 1, 9 do
    if tmp == false then
      local x_1, y_1, z_1 = CoordDivBlock(pos.x + self.m_landPoints[i][1] * 100, pos.y, pos.z + self.m_landPoints[i][2] * 100)
      local topHeight = self.m_pMobActor:getWorld():getTopHeight(x_1, z_1)
      if topHeight >= pos.y / 100 then
        return false
      end
      local blockid = self.m_pMobActor:getWorld():getBlockID(x_1, topHeight - 1, z_1)
      if not self:IsInTable(blockid) and topHeight ~= 0 then
        self.m_DelayTick = math.random(2, 10)
        self.m_TargetPos = WCoord()
        self.m_TargetPos.x = x_1
        self.m_TargetPos.y = topHeight
        self.m_TargetPos.z = z_1
        self.m_Stopflag = true
        self.m_getRestTick = 10
        self.m_motionTick = 0
        self.m_SoundTick = 0
        self.m_allTick = 0
        local TargetPos = BlockBottomCenter(self.m_TargetPos)
        self.livingLocomotion.m_MoveTarget.x = TargetPos.x
        self.livingLocomotion.m_MoveTarget.y = TargetPos.y
        self.livingLocomotion.m_MoveTarget.z = TargetPos.z
        self.livingLocomotion.m_HasTarget = true
        self.livingLocomotion:setBehaviorOn(2048)
        tmp = true
        return true
      end
    end
  end
  return false
end

function AILuaBirdRest:continueRun()
  if self.m_allTick > 20 then
    return false
  end
  if self.m_TargetPos then
    local mobpos = self.m_pMobActor:getLocoMotion():getPosition()
    local disPos = mobpos - self.m_TargetPos * 100
    local dist = disPos:length()
    if dist < 100 and self.m_DelayTick <= 0 and self.m_Stopflag == false then
      self.m_DelayRestTick = 5
      return false
    end
    if 0 >= self.m_getRestTick and self.m_Stopflag == true then
      self.m_DelayRestTick = 5
      return false
    end
    local blockid = self.m_pMobActor:getWorld():getBlockID(mobpos.x / 100, mobpos.y / 100 - 1, mobpos.z / 100)
    if self:IsInTable(blockid) and dist < 100 then
      self.m_DelayRestTick = 5
      return false
    end
    if self.m_pMobActor:getAttrib():getHP() ~= self.m_Hp then
      self.m_Hp = self.m_pMobActor:getAttrib():getHP()
      self.m_DelayRestTick = 5
      return false
    end
    if dist < 100 and 0 < self.m_motionTick and 0 < mobpos.y % 100 then
      self.m_motionTick = 0
      self.m_DelayRestTick = 5
      return false
    end
  else
    return false
  end
  return true
end

function AILuaBirdRest:isInterruptible()
  return true
end

function AILuaBirdRest:start()
end

function AILuaBirdRest:reset()
end

function AILuaBirdRest:update()
  self.m_allTick = self.m_allTick + 1
  if self.m_TargetPos then
    local disPos = self.m_pMobActor:getLocoMotion():getPosition() - self.livingLocomotion.m_MoveTarget
    local tmp = self.m_pMobActor:getLocoMotion():getPosition()
    local dist = disPos:length()
    if 100 <= dist and dist < 250 and self.m_DelayTick > 0 and self.m_Stopflag == true then
      self.m_pMobActor:playAnimById(100897)
    end
    if dist < 100 and self.m_DelayTick > 0 and self.m_motionTick == 0 then
      self.livingLocomotion.m_HasTarget = false
      self.livingLocomotion.m_MoveTarget.x = tmp.x
      self.livingLocomotion.m_MoveTarget.y = tmp.y - 100
      self.livingLocomotion.m_MoveTarget.z = tmp.z
      self.m_DelayTick = self.m_DelayTick - 1
      local motion_rand = math.random(1, 3)
      self.m_Stopflag = false
      if self.m_pMobActor:getBody():getNowPlaySeqID() ~= self.m_motions[motion_rand] then
        self.m_pMobActor:playAnimById(self.m_motions[motion_rand])
        self.m_motionTick = 4
      end
    end
    if dist < 100 and self.m_DelayTick > 0 and 0 < self.m_motionTick then
      self.m_motionTick = self.m_motionTick - 1
    end
    local num = math.random(1, 100)
    if self.m_SoundTick == 0 and num < 50 then
      ActorComponentCallModule(self.m_pMobActor, "SoundComponent", "playSound", "ent.3622.chirp1", 1, 1)
      self.m_SoundTick = 5
    end
  end
  if 0 < self.m_getRestTick then
    self.m_getRestTick = self.m_getRestTick - 1
  end
  if 0 < self.m_SoundTick then
  end
end

function AILuaBirdRest:setMutexBits(iMutex)
  self.iMutex = iMutex
end

function AILuaBirdRest:getMutexBits()
  return self.iMutex
end

function AILuaBirdRest:canInterruptInteract()
  return false
end

function AILuaBirdRest:canInterruptedByInteract()
  return true
end

function AILuaBirdRest:getMotionType()
  return IDLE
end
