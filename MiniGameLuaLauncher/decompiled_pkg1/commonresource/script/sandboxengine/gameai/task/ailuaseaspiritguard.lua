AILuaSeaSpiritGuard = {}
AILuaSeaSpiritGuard.iMutex = 0
AILuaSeaSpiritGuard.m_pMobActor = nil
AILuaSeaSpiritGuard.m_TickNum = 4
AILuaSeaSpiritGuard.m_TickCount = 0
AILuaSeaSpiritGuard.m_bPriority = 10
AILuaSeaSpiritGuard.m_isRunning = false
AILuaSeaSpiritGuard.m_Range = 56
AILuaSeaSpiritGuard.m_ValidPos = WCoord()
AILuaSeaSpiritGuard.m_MoveRange = 16
AILuaSeaSpiritGuard.m_Target = nil
AILuaSeaSpiritGuard.m_Age = 0
AILuaSeaSpiritGuard.m_IsTakeOff = false
AILuaSeaSpiritGuard.m_MaxTime = 10
AILuaSeaSpiritGuard.m_MaxTimeAdd = 0

function AILuaSeaSpiritGuard:new(pActor, bPriority, tickNum, range, maxTime)
  local newclass = {}
  setmetatable(newclass, self)
  self.__index = self
  newclass.m_pMobActor = pActor
  newclass.m_bPriority = bPriority
  newclass.m_isRunning = false
  newclass.m_TickNum = tickNum
  newclass.m_TickCount = 0
  newclass.m_Range = range
  newclass.m_MoveRange = 16
  newclass.m_Age = 0
  newclass.m_MaxTime = maxTime
  newclass.m_MaxTimeAdd = 0
  return newclass
end

function AILuaSeaSpiritGuard:willRun()
  return true
end

function AILuaSeaSpiritGuard:start()
  if not self.m_pMobActor or not self.m_pMobActor:getWorld() then
    return
  end
  self.m_pMobActor:playAnim(SEQ_STAND)
  local livingLocomotion = tolua.cast(self.m_pMobActor:getLocoMotion(), "LivingLocoMotion")
  if livingLocomotion then
    livingLocomotion:setBehaviorOn(16)
    livingLocomotion.m_SpeedMultiple = 1
  end
end

function AILuaSeaSpiritGuard:continueRun()
  return true
end

function AILuaSeaSpiritGuard:isInterruptible()
  return true
end

function AILuaSeaSpiritGuard:reset()
  local livingLocomotion = tolua.cast(self.m_pMobActor:getLocoMotion(), "LivingLocoMotion")
  if livingLocomotion then
    livingLocomotion:setBehaviorOff(16)
    self.m_pMobActor:playAnim(SEQ_STAND)
  end
end

function AILuaSeaSpiritGuard:update()
  if not self.m_pMobActor or not self.m_pMobActor:getWorld() then
    return
  end
  local ActorSeaSpiritGuarding = tolua.cast(self.m_pMobActor, "ActorSeaSpiritGuarding")
  local livingLocomotion = tolua.cast(self.m_pMobActor:getLocoMotion(), "LivingLocoMotion")
  if ActorSeaSpiritGuarding then
    local guardPos = ActorSeaSpiritGuarding:getGuardPos()
    local length = (guardPos - self.m_pMobActor:getPosition()):length()
    if self.m_IsTakeOff then
      if livingLocomotion then
        livingLocomotion.m_MoveTarget = guardPos
      end
      if length < 20 * BLOCK_SIZE then
        self.m_IsTakeOff = false
      end
    end
    if length > self.m_Range * BLOCK_SIZE then
      self.m_Target = nil
      ActorComponentCallModule(self.m_pMobActor, "ToAttackTargetComponent", "setTarget", nil)
      if livingLocomotion then
        livingLocomotion.m_HasTarget = false
      end
      self.m_IsTakeOff = true
      return
    end
  end
  if self.m_Target then
    local dist = self.m_Target:getPosition() - self.m_pMobActor:getPosition()
    if not self.m_Target:getLivingAttrib():hasBuff(1025, 1) and dist:length() < self.m_MoveRange * BLOCK_SIZE and not self.m_Target:isDead() and not self.m_Target:needClear() then
      if livingLocomotion then
        livingLocomotion.m_MoveTarget = self.m_Target:getPosition()
      end
    else
      self.m_Target = nil
      ActorComponentCallModule(self.m_pMobActor, "ToAttackTargetComponent", "setTarget", nil)
      if livingLocomotion then
        livingLocomotion.m_HasTarget = false
      end
    end
  else
    local playerList = std.vector_ClientPlayer__()
    local target = ActorComponentCallModule(self.m_pMobActor, "ToAttackTargetComponent", "getTarget")
    if target == nil and CurWorld and not CurWorld:isGameMakerMode() then
      AIFunctionMgr:selectAllPlayers(playerList, self.m_pMobActor, self.m_MoveRange * BLOCK_SIZE)
      for i = 0, playerList:size() - 1 do
        local player = playerList[i]
        if player and not player:getLivingAttrib():hasBuff(1025, 1) and not player:isInvulnerable(self.m_pMobActor) then
          target = player
        end
      end
    end
    if target then
      self.m_Target = target
      ActorComponentCallModule(self.m_pMobActor, "ToAttackTargetComponent", "setTarget", target)
      if livingLocomotion then
        livingLocomotion.m_HasTarget = true
        livingLocomotion.m_MoveTarget = self.m_Target:getPosition()
      end
    else
      local age = self.m_pMobActor:getAge()
      if age - self.m_MaxTimeAdd > self.m_MaxTime * 20 then
        self.m_MaxTimeAdd = age
        if ActorSeaSpiritGuarding then
          local guardPos = ActorSeaSpiritGuarding:getGuardPos()
          local length = (guardPos - self.m_pMobActor:getPosition()):length()
          if length > 20 * BLOCK_SIZE then
            self.m_IsTakeOff = true
          end
        end
      end
      if not self.m_IsTakeOff and age - self.m_Age > 40 then
        local ret, x, y, z = self.m_pMobActor:getLocoMotion():findRandTargetBlock(0, 0, 0, self.m_MoveRange / 2, self.m_MoveRange / 2, nil)
        if ret then
          self.m_ValidPos:setElement(x, y, z)
          if livingLocomotion and not livingLocomotion.m_HasTarget then
            livingLocomotion.m_MoveTarget = self.m_ValidPos
          end
          self.m_Age = age
        end
      end
    end
  end
end

function AILuaSeaSpiritGuard:setMutexBits(iMutex)
  self.iMutex = iMutex
end

function AILuaSeaSpiritGuard:getMutexBits()
  return self.iMutex
end

function AILuaSeaSpiritGuard:canInterruptInteract()
  return false
end

function AILuaSeaSpiritGuard:canInterruptedByInteract()
  return true
end

function AILuaSeaSpiritGuard:getMotionType()
  return WANDER
end
