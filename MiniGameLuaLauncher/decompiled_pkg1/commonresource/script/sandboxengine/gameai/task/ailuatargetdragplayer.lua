AILuaTargetDragPlayer = {}
AILuaTargetDragPlayer.iMutex = 1
AILuaTargetDragPlayer.m_pMobActor = nil
AILuaTargetDragPlayer.m_TickNum = 4
AILuaTargetDragPlayer.m_TickCount = 0
AILuaTargetDragPlayer.m_bPriority = 0
AILuaTargetDragPlayer.m_isRunning = false
AILuaTargetDragPlayer.m_Prob = 50
AILuaTargetDragPlayer.m_Range = 600
AILuaTargetDragPlayer.m_TargetPosX = 0
AILuaTargetDragPlayer.m_TargetPosY = 0
AILuaTargetDragPlayer.m_TargetPosZ = 0
AILuaTargetDragPlayer.m_DelayTick = 10

function AILuaTargetDragPlayer:new(pActor, bPriority, tickNum, prob, range)
  local newclass = {}
  setmetatable(newclass, self)
  self.__index = self
  newclass.m_pMobActor = pActor
  newclass.m_bPriority = bPriority
  newclass.m_TickNum = tickNum
  newclass.m_Prob = prob
  newclass.m_Range = range
  newclass.m_isRunning = false
  newclass.m_DelayTick = 10
  return newclass
end

function AILuaTargetDragPlayer:willRun()
  if not self.m_pMobActor then
    return false
  end
  if self.m_DelayTick > 0 then
    self.m_DelayTick = self.m_DelayTick - 1
    return false
  end
  self.m_DelayTick = 10
  if self.m_pMobActor:getIsBrokenTail() then
    return false
  end
  local pTarget = self.m_pMobActor:getActorMgr():selectNearPlayerDefault(self.m_pMobActor:getLocoMotion():getPosition(), self.m_Range)
  if pTarget then
    self.m_Target = pTarget:getObjId()
    return true
  end
  return false
end

function AILuaTargetDragPlayer:continueRun()
  if self.m_DelayTick > 0 then
    self.m_DelayTick = self.m_DelayTick - 1
    return true
  end
  return false
end

function AILuaTargetDragPlayer:isInterruptible()
  return true
end

function AILuaTargetDragPlayer:start()
  self.m_DelayTick = 10
  local target = CurWorld:getActorMgr():findActorByWID(self.m_Target)
  if target then
    self.m_pMobActor:playAnim(SEQ_SCORPION_DEADLY)
    local pos = self.m_pMobActor:getLocoMotion():getPosition()
    target:setPosition(pos.x + 2 * BLOCK_SIZE, pos.y, pos.z + 2 * BLOCK_SIZE)
    self.m_pMobActor:doActualAttack(target)
    threadpool:delay(1, function()
      self.m_pMobActor:stopAnim(SEQ_SCORPION_DEADLY)
    end)
  end
end

function AILuaTargetDragPlayer:reset()
  self.m_DelayTick = 10
end

function AILuaTargetDragPlayer:update()
end

function AILuaTargetDragPlayer:setMutexBits(iMutex)
  self.iMutex = iMutex
end

function AILuaTargetDragPlayer:getMutexBits()
  return self.iMutex
end

function AILuaTargetDragPlayer:canInterruptInteract()
  return false
end

function AILuaTargetDragPlayer:canInterruptedByInteract()
  return true
end

function AILuaTargetDragPlayer:getMotionType()
  return IDLE
end
