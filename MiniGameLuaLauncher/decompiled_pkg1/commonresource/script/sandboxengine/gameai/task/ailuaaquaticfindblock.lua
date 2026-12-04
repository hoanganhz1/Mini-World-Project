AILuaAquaticFindBlock = {}
AILuaAquaticFindBlock.iMutex = 3
AILuaAquaticFindBlock.m_pMobActor = nil
AILuaAquaticFindBlock.m_TickNum = 4
AILuaAquaticFindBlock.m_TickCount = 0
AILuaAquaticFindBlock.m_bPriority = 0
AILuaAquaticFindBlock.m_isRunning = false
AILuaAquaticFindBlock.m_BlockId = 106
AILuaAquaticFindBlock.m_Range = 6
AILuaAquaticFindBlock.m_TargetPos = nil
AILuaAquaticFindBlock.m_AnimTick = 0
AILuaAquaticFindBlock.m_playStatus = 0
AILuaAquaticFindBlock.m_tickCD = 1000
AILuaAquaticFindBlock.m_playTick = 1000
AILuaAquaticFindBlock.m_lastTickNum = 0
local bit = require("bit")

function AILuaAquaticFindBlock:new(pActor, bPriority, tickNum, blockid, range, random, animIdx, findBottomBlock)
  local newclass = {}
  setmetatable(newclass, self)
  self.__index = self
  newclass.m_pMobActor = pActor
  newclass.m_bPriority = bPriority
  newclass.m_TickNum = tickNum
  newclass.m_BlockId = blockid
  newclass.m_Range = range
  newclass.m_isRunning = false
  newclass.m_TargetPos = WCoord()
  newclass.m_randomNum = random or 100
  newclass.m_animIdx = animIdx or 1
  newclass.m_findBottomBlock = findBottomBlock or false
  if pActor then
    newclass.livingLocomotion = tolua.cast(pActor:getLocoMotion(), "LivingLocoMotion")
  end
  return newclass
end

function AILuaAquaticFindBlock:checkIsTargetBlock()
  local pos = self.m_pMobActor:getPosition() / 100
  local isFind = false
  for z = -1, 1 do
    for x = -1, 1 do
      isFind = isFind or self.m_pMobActor:getWorld():getBlockID(pos.x + x, pos.y, pos.z + z) == self.m_BlockId
    end
  end
  isFind = isFind and self.m_pMobActor:getWorld():getBlockID(self.m_TargetPos.x, self.m_TargetPos.y, self.m_TargetPos.z) == self.m_BlockId
  return isFind
end

function AILuaAquaticFindBlock:willRun()
  self.m_lastTickNum = tolua.cast(self.m_pMobActor, "ActorHippocampus"):getBindTick()
  if self.m_playStatus ~= 0 or self.m_lastTickNum ~= 0 and self.m_lastTickNum + self.m_tickCD >= self.m_pMobActor:getAge() then
    return false
  end
  if self.m_playStatus == 0 and not self.m_pMobActor:getAIAngry() and math.random(1, 100) <= self.m_randomNum then
    local ret, x, y, z = AIFunctionMgr:GetNearestBlockPos(self.m_pMobActor, self.m_BlockId, self.m_Range, 0, 0, 0)
    if ret then
      if self.m_findBottomBlock then
        local check = true
        while check do
          local nextY = y - 1
          if self.m_pMobActor:getWorld():getBlockID(x, nextY, z) == self.m_BlockId then
            y = nextY
          else
            check = false
          end
        end
      end
      if self.m_findBottomBlock then
        local data = self.m_pMobActor:getWorld():getBlockData(x, y, z)
        if bit.band(data, 8) == 8 then
          return false
        else
          self.m_pMobActor:getWorld():setBlockData(x, y, z, bit.bor(data, 8))
        end
      end
      self.m_TargetPos.x = x
      self.m_TargetPos.y = y
      self.m_TargetPos.z = z
      return true
    end
  end
  return false
end

function AILuaAquaticFindBlock:continueRun()
  if self.m_pMobActor:getIsHideStatus() or ActorComponentCallModule(self.m_pMobActor, "ToAttackTargetComponent", "getTarget") or self.m_pMobActor:getBeHurtTarget() or tolua.cast(self.m_pMobActor, "ActorHippocampus"):getCurModel() == 3 or self.m_playStatus == 0 then
    return false
  end
  if self.m_playStatus == 2 and not self:checkIsTargetBlock() then
    return false
  end
  return true
end

function AILuaAquaticFindBlock:checkResetColor()
  if self.m_pMobActor:getAIAngry() or ActorComponentCallModule(self.m_pMobActor, "ToAttackTargetComponent", "getTarget") or self.m_pMobActor:getBeHurtTarget() then
    tolua.cast(self.m_pMobActor, "ActorHippocampus"):changeColor(0)
  end
end

function AILuaAquaticFindBlock:isInterruptible()
  return true
end

function AILuaAquaticFindBlock:start()
  if self.m_TargetPos.x ~= 0 and self.m_TargetPos.y ~= 0 and self.m_TargetPos.z ~= 0 then
    self.livingLocomotion:tryMovoTo(self.m_TargetPos.x * 100, self.m_TargetPos.y * 100, self.m_TargetPos.z * 100)
    self.m_playStatus = 1
  end
end

function AILuaAquaticFindBlock:reset()
  if self.m_TargetPos:length() > 0 and self.m_findBottomBlock then
    local data = self.m_pMobActor:getWorld():getBlockData(self.m_TargetPos.x, self.m_TargetPos.y, self.m_TargetPos.z)
    self.m_pMobActor:getWorld():setBlockData(self.m_TargetPos.x, self.m_TargetPos.y, self.m_TargetPos.z, bit.band(data, 7))
  end
  self.m_TargetPos:setElement(0, 0, 0)
  self.m_playStatus = 0
  self.m_pMobActor:playAnim(SEQ_WALK, true, 0)
  tolua.cast(self.m_pMobActor, "ActorHippocampus"):changeColor(0)
end

function AILuaAquaticFindBlock:update()
  if self.m_playStatus == 1 then
    if self:checkIsTargetBlock() then
      tolua.cast(self.m_pMobActor, "ActorHippocampus"):changeColor(self.m_BlockId)
      self.m_lastTickNum = self.m_pMobActor:getAge()
      self.m_playStatus = 2
    end
  elseif self.m_playStatus == 2 and self.m_lastTickNum > 0 and self.m_lastTickNum + self.m_playTick < self.m_pMobActor:getAge() then
    tolua.cast(self.m_pMobActor, "ActorHippocampus"):changeColor(0)
    self.m_playStatus = 0
  end
end

function AILuaAquaticFindBlock:setMutexBits(iMutex)
  self.iMutex = iMutex
end

function AILuaAquaticFindBlock:getMutexBits()
  return self.iMutex
end

function AILuaAquaticFindBlock:canInterruptInteract()
  return true
end

function AILuaAquaticFindBlock:canInterruptedByInteract()
  return true
end

function AILuaAquaticFindBlock:getMotionType()
  return IDLE
end
