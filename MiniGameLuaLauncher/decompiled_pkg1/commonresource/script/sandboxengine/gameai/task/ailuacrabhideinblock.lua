AILuaCrabHideInBlock = {}
AILuaCrabHideInBlock.iMutex = 1
AILuaCrabHideInBlock.m_pMobActor = nil
AILuaCrabHideInBlock.m_TickNum = 4
AILuaCrabHideInBlock.m_TickCount = 0
AILuaCrabHideInBlock.m_bPriority = 0
AILuaCrabHideInBlock.m_isRunning = false
AILuaCrabHideInBlock.m_BlockId = 106
AILuaCrabHideInBlock.m_Range = 6
AILuaCrabHideInBlock.m_TargetPos = nil
AILuaCrabHideInBlock.m_AnimTick = 0
AILuaCrabHideInBlock.m_clearTick = -1
AILuaCrabHideInBlock.m_playingAnim = false
AILuaCrabHideInBlock.m_standPosRecord = {0, 0}
local bit = require("bit")

function AILuaCrabHideInBlock:new(pActor, bPriority, tickNum, blockid, range, random, animIdx)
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
  newclass.m_randomNum = random or 100
  newclass.m_animIdx = animIdx or 1
  return newclass
end

function AILuaCrabHideInBlock:willRun()
  if not self.m_pMobActor:getAIAngry() and math.random(1, 100) <= self.m_randomNum then
    local ret, x, y, z = AIFunctionMgr:GetNearestBlockPos(self.m_pMobActor, self.m_BlockId, self.m_Range, 0, 0, 0, true)
    if ret then
      local data = self.m_pMobActor:getWorld():getBlockData(x, y, z)
      if self.m_TargetPos == nil then
        self.m_TargetPos = WCoord()
      end
      if bit.band(data, 8) < 8 or self.m_BlockId == 346 then
        self.m_TargetPos.x = x
        self.m_TargetPos.y = y
        self.m_TargetPos.z = z
        return true
      end
    end
  end
  return false
end

function AILuaCrabHideInBlock:continueRun()
  if self.m_pMobActor:getIsHideStatus() or self.m_pMobActor:getAIAngry() or self.m_standPosRecord[1] == -1 then
    return false
  end
  return true
end

function AILuaCrabHideInBlock:isInterruptible()
  return true
end

function AILuaCrabHideInBlock:start()
  if self.m_pMobActor and self.m_TargetPos:length() > 0 then
    local TargetPos = BlockBottomCenter(self.m_TargetPos)
    self.m_pMobActor:getNavigator():clearPathEntity()
    self.m_standPosRecord[1] = 0
    tolua.cast(self.m_pMobActor:getLocoMotion(), "CrabLocoMotion"):setTargetPos(TargetPos.x, TargetPos.y, TargetPos.z, 1, 2)
  end
end

function AILuaCrabHideInBlock:reset()
  self.m_clearTick = -1
  self.m_TargetPos:setElement(0, 0, 0)
  self.m_playingAnim = false
  self.m_pMobActor:getNavigator():clearPathEntity()
  self.m_standPosRecord = {-1, -1}
end

function AILuaCrabHideInBlock:update()
  if self.m_clearTick ~= -1 then
    if not self.m_playingAnim then
      self.m_playingAnim = true
      self.m_pMobActor:getBody():stopAnimBySeqId(100100)
      self.m_pMobActor:playAnim(SEQ_CRAB_DIG_BLOCK)
    end
    if self.m_clearTick + 30 <= self.m_pMobActor:getAge() then
      tolua.cast(self.m_pMobActor, "ActorCrab"):removeSelfAndSetBlockData(self.m_TargetPos, self.m_BlockId)
    end
    return
  end
  local mobAttrib = self.m_pMobActor:getMobAttrib()
  if mobAttrib and mobAttrib:getBuffNum() > 0 and mobAttrib:HasBadBuff() then
    return
  end
  if self.m_TargetPos then
    local disPos = self.m_pMobActor:getLocoMotion():getPosition() - BlockBottomCenter(self.m_TargetPos)
    local dist = disPos:length()
    if self.m_standPosRecord[1] == dist then
      self.m_standPosRecord[2] = self.m_standPosRecord[2] + 1
    else
      self.m_standPosRecord[1] = dist
    end
    if self.m_standPosRecord[2] >= 20 then
      self:reset()
      return
    end
    if dist <= 140 and 0 <= disPos.y and disPos.y < 90 then
      local id = self.m_pMobActor:getWorld():getBlockID(self.m_TargetPos.x, self.m_TargetPos.y, self.m_TargetPos.z)
      if id == self.m_BlockId then
        local data = self.m_pMobActor:getWorld():getBlockData(self.m_TargetPos.x, self.m_TargetPos.y, self.m_TargetPos.z)
        if bit.band(data, 8) < 8 or self.m_BlockId == 346 then
          self.m_clearTick = self.m_pMobActor:getAge()
          self.m_pMobActor:getNavigator():clearPathEntity()
        else
          self:reset()
        end
      end
    end
  end
end

function AILuaCrabHideInBlock:setMutexBits(iMutex)
  self.iMutex = iMutex
end

function AILuaCrabHideInBlock:getMutexBits()
  return self.iMutex
end

function AILuaCrabHideInBlock:canInterruptInteract()
  return false
end

function AILuaCrabHideInBlock:canInterruptedByInteract()
  return true
end

function AILuaCrabHideInBlock:getMotionType()
  return IDLE
end
