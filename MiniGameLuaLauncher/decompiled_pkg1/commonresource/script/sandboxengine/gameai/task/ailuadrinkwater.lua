AILuaDrinkWater = {}
AILuaDrinkWater.iMutex = 1
AILuaDrinkWater.m_pMobActor = nil
AILuaDrinkWater.m_TickNum = 4
AILuaDrinkWater.m_TickCount = 0
AILuaDrinkWater.m_bPriority = 0
AILuaDrinkWater.m_isRunning = false
AILuaDrinkWater.m_DelayTick = 5
AILuaDrinkWater.m_TargetPos = nil
AILuaDrinkWater.m_EatFlag = 0
AILuaDrinkWater.m_EatTime = 0
AILuaDrinkWater.m_Probability = 0
AILuaDrinkWater.m_SearchBlockDist = 0

function AILuaDrinkWater:new(pActor, bPriority, tickNum, searchBlockDist, probability)
  local newclass = {}
  setmetatable(newclass, self)
  self.__index = self
  newclass.m_pMobActor = pActor
  newclass.m_bPriority = bPriority
  newclass.m_isRunning = false
  newclass.m_TickNum = tickNum
  newclass.m_TickCount = 0
  newclass.m_Probability = probability
  newclass.m_SearchBlockDist = searchBlockDist
  newclass.m_EatFlag = 0
  newclass.m_EatTime = 0
  return newclass
end

function AILuaDrinkWater:willRun()
  if self.m_DelayTick > 0 then
    self.m_DelayTick = self.m_DelayTick - 1
    return false
  end
  self.m_DelayTick = 5
  local dist = math.ceil(self.m_SearchBlockDist / BLOCK_SIZE)
  if self.m_TargetPos == nil then
    self.m_TargetPos = WCoord()
  end
  local ret, x, y, z = ActorComponentCallModule(self.m_pMobActor, "FindComponent", "findNearestBlock", 0, 0, 0, 3, dist)
  if ret == false then
    ret, x, y, z = ActorComponentCallModule(self.m_pMobActor, "FindComponent", "findNearestBlock", 0, 0, 0, 4, dist)
  end
  if ret and BlockUtil:GenRandomInt(99) < self.m_Probability then
    self.m_TargetPos.x = x
    self.m_TargetPos.y = y
    self.m_TargetPos.z = z
    self.m_Blockid = self.m_pMobActor:getWorld():getBlockID(self.m_TargetPos)
    local TargetPos = BlockBottomCenter(self.m_TargetPos)
    self.m_pMobActor:getNavigator():tryMoveTo(TargetPos.x, TargetPos.y, TargetPos.z, 1)
    return true
  end
  return false
end

function AILuaDrinkWater:continueRun()
  if self.m_EatFlag == 2 then
    return false
  end
  local blockid = self.m_pMobActor:getWorld():getBlockID(self.m_TargetPos)
  if blockid ~= self.m_Blockid then
    return false
  end
  if self.m_EatFlag == -1 then
    return false
  end
  local disPos = self.m_pMobActor:getLocoMotion():getPosition() - BlockBottomCenter(self.m_TargetPos)
  local dist = disPos:length()
  if dist > self.m_SearchBlockDist * 1.5 then
    return false
  end
  return true
end

function AILuaDrinkWater:isInterruptible()
  return true
end

function AILuaDrinkWater:start()
  self.m_EatFlag = 0
  self.m_EatTime = 0
  self.m_DelayTick = 5
end

function AILuaDrinkWater:reset()
  self.m_DelayTick = 5
  self.m_pMobActor:stopAnim(176)
  self.m_pMobActor:getBody():setCurAnim(0, 0)
  self.m_pMobActor:getNavigator():clearPathEntity()
end

function AILuaDrinkWater:update()
  if self.m_EatFlag == 1 and self.m_EatTime + 65 < self.m_pMobActor:getAge() then
    self.m_pMobActor:getMobAttrib():addFood(10)
    self.m_EatFlag = 2
    return
  end
  if self.m_DelayTick > 0 then
    self.m_DelayTick = self.m_DelayTick - 1
    return
  end
  self.m_DelayTick = 5
  local BLOCK_SIZE = 100
  local disPos = self.m_pMobActor:getLocoMotion():getPosition() - BlockBottomCenter(self.m_TargetPos)
  local dist = disPos:length()
  if self.m_EatFlag == 0 and dist <= BLOCK_SIZE * 4.5 and self.m_pMobActor:getWorld():getBlockID(self.m_TargetPos) == self.m_Blockid then
    self.m_pMobActor:faceWorldPos(BlockBottomCenter(self.m_TargetPos), 180, 180)
    self.m_pMobActor:getNavigator():clearPathEntity()
    self.m_pMobActor:playAnim(SEQ_CAMEL_DRINK)
    ActorComponentCallModule(self.m_pMobActor, "SoundComponent", "playSound", "ent.3822.drink", 1, 1)
    self.m_EatTime = self.m_pMobActor:getAge()
    self.m_EatFlag = 1
  end
  if self.m_EatFlag == 0 and self.m_pMobActor:getNavigator():noPath() then
    self.m_EatFlag = -1
  end
end

function AILuaDrinkWater:setMutexBits(iMutex)
  self.iMutex = iMutex
end

function AILuaDrinkWater:getMutexBits()
  return self.iMutex
end

function AILuaDrinkWater:canInterruptInteract()
  return false
end

function AILuaDrinkWater:canInterruptedByInteract()
  return true
end

function AILuaDrinkWater:getMotionType()
  return WANDER
end
