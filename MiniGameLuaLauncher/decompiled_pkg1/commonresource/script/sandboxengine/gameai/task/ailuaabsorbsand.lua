AILuaAbsorbSand = {}
AILuaAbsorbSand.iMutex = 3
AILuaAbsorbSand.m_pMobActor = nil
AILuaAbsorbSand.m_TickNum = 4
AILuaAbsorbSand.m_TickCount = 0
AILuaAbsorbSand.m_bPriority = 0
AILuaAbsorbSand.m_isRunning = false
AILuaAbsorbSand.m_DelayTick = 5
AILuaAbsorbSand.m_TargetID = 0
AILuaAbsorbSand.m_Num = 0
AILuaAbsorbSand.m_Dist = 0

function AILuaAbsorbSand:new(pActor, bPriority, tickNum, dist)
  local newclass = {}
  setmetatable(newclass, self)
  self.__index = self
  newclass.m_pMobActor = tolua.cast(pActor, "ActorSandMan")
  newclass.m_bPriority = bPriority
  newclass.m_isRunning = false
  newclass.m_TickNum = tickNum
  newclass.m_TickCount = 0
  newclass.m_DelayTick = 5
  newclass.m_TargetID = 0
  newclass.m_Dist = dist
  newclass.m_Num = 0
  return newclass
end

function AILuaAbsorbSand:willRun()
  if self.m_DelayTick > 0 then
    self.m_DelayTick = self.m_DelayTick - 1
    return false
  end
  self.m_DelayTick = 5
  if self.m_pMobActor == nil or self.m_pMobActor:isDead() or self.m_pMobActor:needClear() then
    return false
  end
  if self.m_pMobActor:getAbsorbSandNum() >= LuaInterface:get_lua_const().sandman_absorbsand_max then
    return false
  end
  local blockid1 = AIFunctionMgr:findNearestActor(self.m_pMobActor, 106, self.m_Dist, 2)
  local blockid2 = AIFunctionMgr:findNearestActor(self.m_pMobActor, 29, self.m_Dist, 2)
  if blockid1 ~= 0 then
    self.m_TargetID = blockid1
    return true
  elseif blockid2 ~= 0 then
    self.m_TargetID = blockid2
    return true
  else
    self.m_TargetID = 0
  end
  return false
end

function AILuaAbsorbSand:continueRun()
  if self.m_DelayTick > 0 then
    self.m_DelayTick = self.m_DelayTick - 1
    return true
  end
  if self.m_pMobActor:getWorld():getActorMgr():findActorByWID(self.m_TargetID) then
    return true
  end
  return false
end

function AILuaAbsorbSand:isInterruptible()
  return true
end

function AILuaAbsorbSand:start()
  self.m_pMobActor:playAnim(SEQ_SANDMAN_ABSORB)
  ActorComponentCallModule(self.m_pMobActor, "SoundComponent", "playSound", "npc.pick", 1, 1)
  local actor = self.m_pMobActor:getWorld():getActorMgr():findActorByWID(self.m_TargetID)
  local item = tolua.cast(actor, "ClientItem")
  self.m_Num = item:getItemNum()
  self.m_pMobActor:getWorld():getEffectMgr():playPickItemEffect(self.m_pMobActor, actor, 0)
  self.m_TargetID = 0
  self.m_DelayTick = 3
end

function AILuaAbsorbSand:reset()
  local actor = self.m_pMobActor:getWorld():getActorMgr():findActorByWID(self.m_TargetID)
  local leftNum = self.m_pMobActor:getAbsorbSandNum() + self.m_Num - LuaInterface:get_lua_const().sandman_absorbsand_max
  if 0 < leftNum then
    ActorComponentCallModule(self.m_pMobActor, "DropItemComponent", "dropItem", 29, leftNum)
  end
  self.m_pMobActor:addAbsorbSandNum(self.m_Num)
  self.m_pMobActor:playAnim(0)
  self.m_DelayTick = 5
end

function AILuaAbsorbSand:update()
end

function AILuaAbsorbSand:setMutexBits(iMutex)
  self.iMutex = iMutex
end

function AILuaAbsorbSand:getMutexBits()
  return self.iMutex
end

function AILuaAbsorbSand:canInterruptInteract()
  return false
end

function AILuaAbsorbSand:canInterruptedByInteract()
  return true
end

function AILuaAbsorbSand:getMotionType()
  return IDLE
end
