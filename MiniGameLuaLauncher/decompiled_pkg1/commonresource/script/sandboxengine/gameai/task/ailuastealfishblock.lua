AILuaStealFishBlock = {}
AILuaStealFishBlock.iMutex = 3
AILuaStealFishBlock.m_pMobActor = nil
AILuaStealFishBlock.m_TickNum = 4
AILuaStealFishBlock.m_TickCount = 0
AILuaStealFishBlock.m_bPriority = 0
AILuaStealFishBlock.m_isRunning = false
AILuaStealFishBlock.m_DelayTick = 5
AILuaStealFishBlock.m_Dist = 1600
AILuaStealFishBlock.m_BlockId = 0
AILuaStealFishBlock.m_Probability = 0
AILuaStealFishBlock.m_TargetPos = nil
AILuaStealFishBlock.m_StopTime = 0
AILuaStealFishBlock.livingLocomotion = nil
AILuaStealFishBlock.blockContainer = nil
AILuaStealFishBlock.EvictedTick = 0

function AILuaStealFishBlock:new(pActor, bPriority, tickNum, blockId, probability)
  local newclass = {}
  setmetatable(newclass, self)
  self.__index = self
  newclass.m_pMobActor = pActor
  newclass.m_bPriority = bPriority
  newclass.m_isRunning = false
  newclass.m_TickNum = tickNum
  newclass.m_TickCount = 0
  newclass.m_DelayTick = 5
  newclass.m_BlockId = blockId
  newclass.m_Probability = probability
  newclass.m_TargetPos = nil
  newclass.m_StopTime = 0
  newclass.EvictedTick = 0
  if pActor then
    newclass.livingLocomotion = tolua.cast(pActor:getLocoMotion(), "LivingLocoMotion")
  end
  return newclass
end

function AILuaStealFishBlock:willRun()
  if self.m_pMobActor == nil then
    return false
  end
  if self.m_pMobActor:getBeEvicted() then
    if self.EvictedTick > 0 then
      if self.m_pMobActor:getAge() - self.EvictedTick >= 48000 then
        self.m_pMobActor:setBeEvicted(false)
        self.EvictedTick = 0
      end
    else
      self.EvictedTick = self.m_pMobActor:getAge()
    end
    return false
  end
  if self.m_pMobActor:getBeHurtTarget() then
    return false
  end
  if 0 < self.m_DelayTick then
    self.m_DelayTick = self.m_DelayTick - 1
    return false
  end
  self.m_DelayTick = 5
  if 0 < self.m_StopTime then
    return false
  end
  local findRange = self.m_pMobActor:getViewDist()
  if BlockUtil:GenRandomInt(99) <= self.m_Probability then
    self.m_Dist = self.m_pMobActor:getViewDist()
    local dist = math.ceil(self.m_Dist / BLOCK_SIZE)
    local ret, x, y, z = ActorComponentCallModule(self.m_pMobActor, "FindComponent", "findNearestBlock", 0, 0, 0, self.m_BlockId, dist)
    if ret then
      local containerMgr = self.m_pMobActor:getWorld():getContainerMgr()
      if containerMgr then
        local container = containerMgr:getContainer(x, y, z)
        if container and container:getObjType() == OBJ_TYPE_FISHFRAME then
          local blockContainer = tolua.cast(container, "FishFrameContainer")
          if blockContainer then
            for index = 1, 3 do
              local itemid = blockContainer:getFishItem(index - 1)
              if 0 < itemid then
                if self.m_TargetPos == nil then
                  self.m_TargetPos = WCoord()
                end
                self.m_TargetPos.x = x
                self.m_TargetPos.y = y
                self.m_TargetPos.z = z
                local TargetPos = BlockBottomCenter(self.m_TargetPos)
                self.livingLocomotion.m_HasTarget = true
                self.livingLocomotion.m_MoveTarget.x = TargetPos.x
                self.livingLocomotion.m_MoveTarget.y = TargetPos.y + 100
                self.livingLocomotion.m_MoveTarget.z = TargetPos.z
                self.livingLocomotion:setBehaviorOn(2048)
                return true
              end
            end
          end
        end
      end
    else
      self.m_TargetPos = nil
    end
  end
  return false
end

function AILuaStealFishBlock:continueRun()
  if self.m_pMobActor:getBeEvicted() then
    return false
  end
  if self.m_pMobActor:getBeHurtTarget() then
    return false
  end
  if self.m_DelayTick > 0 then
    self.m_DelayTick = self.m_DelayTick - 1
    return true
  end
  if self.m_TargetPos then
    local blockid = self.m_pMobActor:getWorld():getBlockID(self.m_TargetPos)
    if blockid ~= self.m_BlockId then
      return false
    end
    local disPos = self.m_pMobActor:getLocoMotion():getPosition() - BlockBottomCenter(self.m_TargetPos)
    local dist = disPos:length()
    if dist > self.m_Dist * 1.5 then
      return false
    end
  end
  if self.m_StopTime == 0 then
    return false
  end
  return true
end

function AILuaStealFishBlock:isInterruptible()
  return true
end

function AILuaStealFishBlock:start()
  self.m_StopTime = 40
  self.m_DelayTick = 3
end

function AILuaStealFishBlock:reset()
  self.m_StopTime = 0
  self.m_DelayTick = 5
  self.blockContainer = nil
  self.m_TargetPos = nil
end

function AILuaStealFishBlock:update()
  if self.m_TargetPos then
    local BLOCK_SIZE = 100
    local disPos = self.m_pMobActor:getLocoMotion():getPosition() - BlockBottomCenter(self.m_TargetPos)
    local dist = disPos:length()
    if dist <= BLOCK_SIZE * 1.5 and self.m_pMobActor:getWorld():getBlockID(self.m_TargetPos) == self.m_BlockId then
      self.livingLocomotion.m_HasTarget = false
      self.livingLocomotion:setBehaviorOff(0)
      self.m_StopTime = self.m_StopTime - 1
      if self.m_StopTime <= 1 then
        local containerMgr = self.m_pMobActor:getWorld():getContainerMgr()
        if containerMgr then
          local container = containerMgr:getContainer(self.m_TargetPos.x, self.m_TargetPos.y, self.m_TargetPos.z)
          if container and container:getObjType() == OBJ_TYPE_FISHFRAME then
            self.blockContainer = tolua.cast(container, "FishFrameContainer")
            if self.blockContainer then
              for i = 1, 3 do
                local ret = self.blockContainer:removeFish(i - 1)
                if ret then
                  break
                end
              end
            end
          end
        end
      end
    end
  end
end

function AILuaStealFishBlock:setMutexBits(iMutex)
  self.iMutex = iMutex
end

function AILuaStealFishBlock:getMutexBits()
  return self.iMutex
end

function AILuaStealFishBlock:canInterruptInteract()
  return false
end

function AILuaStealFishBlock:canInterruptedByInteract()
  return true
end

function AILuaStealFishBlock:getMotionType()
  return IDLE
end
