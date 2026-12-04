AILuaAngryAtkBack = {}
AILuaAngryAtkBack.iMutex = 3
AILuaAngryAtkBack.m_pMobActor = nil
AILuaAngryAtkBack.m_TickNum = 4
AILuaAngryAtkBack.m_TickCount = 0
AILuaAngryAtkBack.m_bPriority = 0
AILuaAngryAtkBack.m_isRunning = false
AILuaAngryAtkBack.m_DelayTick = 5
AILuaAngryAtkBack.m_Speed = false
AILuaAngryAtkBack.m_BackDist = 0
AILuaAngryAtkBack.m_Attacking = false

function AILuaAngryAtkBack:new(pActor, bPriority, tickNum, speed, backDist)
  local newclass = {}
  setmetatable(newclass, self)
  self.__index = self
  newclass.m_pMobActor = pActor
  newclass.m_bPriority = bPriority
  newclass.m_isRunning = false
  newclass.m_TickNum = tickNum
  newclass.m_TickCount = 0
  newclass.m_Speed = speed
  newclass.m_BackDist = backDist
  newclass.AtkTick = 0
  newclass.m_Attacking = false
  return newclass
end

function AILuaAngryAtkBack:willRun()
  local target = ActorComponentCallModule(self.m_pMobActor, "ToAttackTargetComponent", "getTarget")
  if self.m_pMobActor:getAIAngry() == false or nil == target or target:isDead() or target:needClear() then
    return false
  end
  if not AIFunctionMgr:canSeeInAICache(self.m_pMobActor, target:getObjId()) then
    return false
  end
  return true
end

function AILuaAngryAtkBack:continueRun()
  local target = ActorComponentCallModule(self.m_pMobActor, "ToAttackTargetComponent", "getTarget")
  if self.m_pMobActor:getAIAngry() == false or nil == target or target:isDead() or target:needClear() then
    return false
  end
  if not AIFunctionMgr:canSeeInAICache(self.m_pMobActor, target:getObjId()) then
    return false
  end
  local targetpos = target:getLocoMotion():getPosition()
  return self.m_pMobActor:isInHomeDist(targetpos.x, targetpos.y, targetpos.z)
end

function AILuaAngryAtkBack:isInterruptible()
  return true
end

function AILuaAngryAtkBack:start()
  self.m_DelayTick = 5
end

function AILuaAngryAtkBack:reset()
  self.m_Attacking = false
end

function AILuaAngryAtkBack:update()
  local target = ActorComponentCallModule(self.m_pMobActor, "ToAttackTargetComponent", "getTarget")
  if target == nil then
    return
  end
  self.m_pMobActor:setLookAt(target, 30, self.m_pMobActor:getVerticalFaceSpeed())
  if self.m_DelayTick <= 0 then
    self.m_DelayTick = 3
    if AIFunctionMgr:canSeeInAICache(self.m_pMobActor, target:getObjId()) and self.m_pMobActor:getAttrib():getMoveSpeed() * self.m_Speed ~= 0 then
      self.m_pMobActor:getNavigator():tryMoveTo(target, self.m_Speed)
    end
  end
  self.m_DelayTick = self.m_DelayTick - 1
  if AIFunctionMgr:canSeeInAICache(self.m_pMobActor, target:getObjId()) then
    local pAttrib = self.m_pMobActor:getAttrib()
    if self.m_Attacking == true and self.AtkTick + 10 <= self.m_pMobActor:getAge() and pAttrib and not pAttrib:getBuffEffectBankInfo(2034) then
      self.m_Attacking = false
      local dir = Yaw2FowardDir(self.m_pMobActor:getLocoMotion().m_RotateYaw)
      local setmotion = Rainbow.Vector3f()
      setmotion.x = dir.x * self.m_BackDist
      setmotion.y = 0
      setmotion.z = dir.z * self.m_BackDist
      target:setMotionChange(setmotion, true)
    elseif baseAtkDist(target, self.m_pMobActor) and self.AtkTick + 30 <= self.m_pMobActor:getAge() and self.m_pMobActor:getDef().AttackType == 0 then
      self.AtkTick = self.m_pMobActor:getAge()
      ActorComponentCallModule(self.m_pMobActor, "SoundComponent", "playSound", self.m_pMobActor:getMonsterDef().AttackSound, 1, 1)
      self.m_pMobActor:attackActor(target, 2)
      self.m_Attacking = true
    end
  end
end

function AILuaAngryAtkBack:setMutexBits(iMutex)
  self.iMutex = iMutex
end

function AILuaAngryAtkBack:getMutexBits()
  return self.iMutex
end

function AILuaAngryAtkBack:canInterruptInteract()
  return false
end

function AILuaAngryAtkBack:canInterruptedByInteract()
  return true
end

function AILuaAngryAtkBack:getMotionType()
  return ATK_MELEE
end
