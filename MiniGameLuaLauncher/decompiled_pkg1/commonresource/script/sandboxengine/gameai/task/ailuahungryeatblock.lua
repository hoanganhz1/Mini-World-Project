AILuaHungryEatBlock = {}
AILuaHungryEatBlock.iMutex = 1
AILuaHungryEatBlock.m_pMobActor = nil
AILuaHungryEatBlock.m_TickNum = 4
AILuaHungryEatBlock.m_TickCount = 0
AILuaHungryEatBlock.m_bPriority = 0
AILuaHungryEatBlock.m_isRunning = false
AILuaHungryEatBlock.m_Blockid = 0
AILuaHungryEatBlock.m_SearchBlockDist = 0
AILuaHungryEatBlock.m_DelayTick = 5
AILuaHungryEatBlock.m_TargetPos = nil
AILuaHungryEatBlock.m_EatTick = 0
AILuaHungryEatBlock.m_Probability = 0

function AILuaHungryEatBlock:new(pActor, bPriority, tickNum, foodLmt, blockId, searchBlockDist, probability)
  local newclass = {}
  setmetatable(newclass, self)
  self.__index = self
  newclass.m_pMobActor = pActor
  newclass.m_bPriority = bPriority
  newclass.m_isRunning = false
  newclass.m_TickNum = tickNum
  newclass.m_TickCount = 0
  newclass.m_Blockid = blockId
  newclass.m_SearchBlockDist = searchBlockDist
  newclass.m_Probability = probability
  newclass.m_DelayTick = 5
  newclass.m_TargetPos = nil
  pActor:getMobAttrib():setFoodLmtAndMax(foodLmt, foodLmt)
  newclass.m_EatTick = 0
  return newclass
end

function AILuaHungryEatBlock:willRun()
  if self.m_DelayTick > 0 then
    self.m_DelayTick = self.m_DelayTick - 1
    return false
  end
  self.m_DelayTick = 5
  if self.m_pMobActor:getMobAttrib():getHungryStatus() == false then
    return false
  end
  local Def = BlockDefCsv:get(self.m_Blockid)
  if Def == nil then
    return false
  end
  local dist = math.ceil(self.m_SearchBlockDist / BLOCK_SIZE)
  local ret, x, y, z = ActorComponentCallModule(self.m_pMobActor, "FindComponent", "findNearestBlock", 0, 0, 0, self.m_Blockid, dist)
  if self.m_TargetPos == nil then
    self.m_TargetPos = WCoord()
  end
  self.m_TargetPos.x = x
  self.m_TargetPos.y = y
  self.m_TargetPos.z = z
  local TargetPos = BlockBottomCenter(self.m_TargetPos)
  if ret and BlockUtil:GenRandomInt(99) < self.m_Probability then
    self.m_pMobActor:getNavigator():tryMoveTo(TargetPos.x, TargetPos.y, TargetPos.z, 1)
    return true
  end
  return false
end

function AILuaHungryEatBlock:continueRun()
  if self.m_pMobActor:getMobAttrib():getHungryStatus() == false then
    return false
  end
  local blockid = self.m_pMobActor:getWorld():getBlockID(self.m_TargetPos)
  if blockid ~= self.m_Blockid then
    return false
  end
  if self.m_EatTick == -1 then
    return false
  end
  if self.m_DelayTick > 0 then
    return true
  end
  local disPos = self.m_pMobActor:getLocoMotion():getPosition() - BlockBottomCenter(self.m_TargetPos)
  local dist = disPos:length()
  if dist > self.m_SearchBlockDist * 1.5 then
    return false
  end
  return true
end

function AILuaHungryEatBlock:isInterruptible()
  return true
end

function AILuaHungryEatBlock:start()
  self.m_DelayTick = 5
  self.m_EatTick = 0
end

function AILuaHungryEatBlock:reset()
  self.m_DelayTick = 5
  self.m_TargetPos = nil
  self.m_pMobActor:stopAnim(SEQ_EAT)
  self.m_pMobActor:getBody():setCurAnim(0, 0)
  self.m_pMobActor:getNavigator():clearPathEntity()
end

function AILuaHungryEatBlock:update()
  if self.m_EatTick ~= 0 and self.m_EatTick + 65 < self.m_pMobActor:getAge() then
    self.m_pMobActor:destroyBlock(self.m_TargetPos, false, BLOCK_MINE_NONE)
    local blockDef = DefMgr:getBlockDef(self.m_Blockid)
    local Def = DefMgr:getFoodDef(blockDef.PreciseDrop)
    if Def then
      self.m_pMobActor:getMobAttrib():addFood(Def.AddFood)
    else
      self.m_pMobActor:getMobAttrib():addFood(10)
    end
    return
  end
  if 0 < self.m_DelayTick then
    self.m_DelayTick = self.m_DelayTick - 1
  else
    self.m_DelayTick = 5
    local BLOCK_SIZE = 100
    local disPos = self.m_pMobActor:getLocoMotion():getPosition() - BlockBottomCenter(self.m_TargetPos)
    local dist = disPos:length()
    if self.m_EatTick == 0 and dist <= BLOCK_SIZE * 4.5 and self.m_pMobActor:getWorld():getBlockID(self.m_TargetPos) == self.m_Blockid then
      self.m_pMobActor:faceWorldPos(BlockBottomCenter(self.m_TargetPos), 180, 180)
      self.m_pMobActor:getNavigator():clearPathEntity()
      self.m_pMobActor:playAnim(SEQ_EAT)
      self.m_EatTick = self.m_pMobActor:getAge()
    end
    if self.m_EatTick == 0 and self.m_pMobActor:getNavigator():noPath() then
      self.m_EatTick = -1
    end
  end
end

function AILuaHungryEatBlock:setMutexBits(iMutex)
  self.iMutex = iMutex
end

function AILuaHungryEatBlock:getMutexBits()
  return self.iMutex
end

function AILuaHungryEatBlock:canInterruptInteract()
  return false
end

function AILuaHungryEatBlock:canInterruptedByInteract()
  return true
end

function AILuaHungryEatBlock:getMotionType()
  return WANDER
end
