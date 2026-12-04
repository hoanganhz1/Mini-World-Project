AILuaHippocampus = {}
AILuaHippocampus.iMutex = 3
AILuaHippocampus.m_pMobActor = nil
AILuaHippocampus.m_TickNum = 4
AILuaHippocampus.m_TickCount = 0
AILuaHippocampus.m_bPriority = 0
AILuaHippocampus.m_isRunning = false
AILuaHippocampus.m_ValidPos = WCoord()
AILuaHippocampus.m_DelayTick = 5
AILuaHippocampus.m_Speed = false
AILuaHippocampus.m_BackDist = 0
AILuaHippocampus.m_Attacking = false
AILuaHippocampus.m_action = 16
AILuaHippocampus.m_AttackMode = 1
AILuaHippocampus.m_AttackFinish = false
AILuaHippocampus.m_lastCheckTime = 0

function AILuaHippocampus:new(pActor, bPriority, tickNum, speed, randomAttak)
  local newclass = {}
  setmetatable(newclass, self)
  self.__index = self
  newclass.m_pMobActor = pActor
  newclass.m_bPriority = bPriority
  newclass.m_isRunning = false
  newclass.m_TickNum = tickNum
  newclass.m_TickCount = 0
  newclass.m_Speed = speed
  newclass.AtkTick = 0
  newclass.m_Attacking = false
  newclass.m_randomAttack = randomAttak
  if pActor then
    newclass.livingLocomotion = tolua.cast(pActor:getLocoMotion(), "LivingLocoMotion")
  end
  return newclass
end

function AILuaHippocampus:setAction(action, isOpen)
  if isOpen then
    if not self.livingLocomotion:isBehaviorOn(action) then
      self.livingLocomotion:setBehaviorOn(action)
    end
  else
    self.livingLocomotion:setBehaviorOff(action)
  end
end

function AILuaHippocampus:attack(idx)
  if idx == 1 then
    self.m_pMobActor:getBody():playAnim(SEQ_ATTACK, 1)
    self.m_pMobActor:attackActor(self.m_pMobActor:getBeHurtTarget())
  else
    self.m_pMobActor:getBody():playAnimBySeqId(100874, 1)
    threadpool:delay(0.5, function()
      if not tolua.isnull(self.m_pMobActor) then
        tolua.cast(self.m_pMobActor, "ActorHippocampus"):attackActorEx(self.m_pMobActor:getBeHurtTarget(), 2)
      end
    end)
  end
end

function AILuaHippocampus:randomAttackMode()
  if self.m_randomAttack then
    self.m_AttackMode = math.random(1, 2)
  else
    self.m_AttackMode = 2
  end
end

function AILuaHippocampus:stopMove()
  self.livingLocomotion:resetVelocity()
  self:setAction(self.m_action, false)
end

function AILuaHippocampus:willRun()
  local BeHurtTarget = self.m_pMobActor:getBeHurtTarget()
  if BeHurtTarget == nil or tolua.cast(self.m_pMobActor, "ActorHippocampus"):checkIsBind() or baseIsSuitableTarget(BeHurtTarget, self.m_pMobActor) == false then
    return false
  end
  self.m_BeHurtTimer = self.m_pMobActor:getBeHurtTimer()
  local BeHurtTargetID = BeHurtTarget:getObjId()
  ActorComponentCallModule(self.m_pMobActor, "ToAttackTargetComponent", "setTarget", BeHurtTarget)
  self.m_pMobActor:showSkin("necklace02", true)
  return true
end

function AILuaHippocampus:start()
  self.m_DelayTick = 5
  self:randomAttackMode()
end

function AILuaHippocampus:continueRun()
  self:randomAttackMode()
  if self.m_Attacking then
    self.m_Attacking = false
  end
  local target = ActorComponentCallModule(self.m_pMobActor, "ToAttackTargetComponent", "getTarget")
  if nil == target or target:isDead() or target:needClear() or not target:isInWater() then
    self.m_pMobActor:showSkin("necklace02", false)
    ActorComponentCallModule(self.m_pMobActor, "ToAttackTargetComponent", "setTarget", nil)
    self.m_pMobActor:setBeHurtTarget(nil)
    return false
  end
  local _dist = target:getPosition() - self.m_pMobActor:getPosition()
  if not AIFunctionMgr:canSeeInAICache(self.m_pMobActor, target:getObjId()) or _dist:length() > 10 * BLOCK_SIZE then
    self.m_pMobActor:showSkin("necklace02", false)
    ActorComponentCallModule(self.m_pMobActor, "ToAttackTargetComponent", "setTarget", nil)
    self.m_pMobActor:setBeHurtTarget(nil)
    return false
  end
  local targetpos = target:getLocoMotion():getPosition()
  return self.m_pMobActor:isInHomeDist(targetpos.x, targetpos.y, targetpos.z)
end

function AILuaHippocampus:isInterruptible()
  return true
end

function AILuaHippocampus:reset()
  self.m_Attacking = false
  self:stopMove()
  self.m_pMobActor:showSkin("necklace02", self.m_pMobActor:getBeHurtTarget() ~= nil)
end

function AILuaHippocampus:moveTo(target)
  if target then
    local pos = target:getPosition()
    self.livingLocomotion:tryMovoTo(pos.x, pos.y, pos.z)
  end
end

function AILuaHippocampus:update()
  local target = ActorComponentCallModule(self.m_pMobActor, "ToAttackTargetComponent", "getTarget")
  if target == nil then
    return
  end
  if self.m_DelayTick <= 0 then
    self.m_DelayTick = 3
    if AIFunctionMgr:canSeeInAICache(self.m_pMobActor, target:getObjId()) and self.m_pMobActor:getAttrib():getMoveSpeed() * self.m_Speed ~= 0 and self.m_AttackMode == 1 then
      self:moveTo(target)
    end
  end
  self.m_DelayTick = self.m_DelayTick - 1
  if AIFunctionMgr:canSeeInAICache(self.m_pMobActor, target:getObjId()) then
    local pAttrib = self.m_pMobActor:getAttrib()
    if self.AtkTick + 30 <= self.m_pMobActor:getAge() then
      if self.livingLocomotion then
        self.m_pMobActor:faceActor(self.m_Target, 20, 20)
      end
      if self.m_AttackMode == 1 then
        if baseAtkDist(target, self.m_pMobActor) then
          self:attack(self.m_AttackMode)
          self.m_Attacking = true
          self.AtkTick = self.m_pMobActor:getAge()
        else
          self:moveTo(target)
        end
      elseif self.m_AttackMode == 2 and self.AtkTick + 60 <= self.m_pMobActor:getAge() then
        self:stopMove()
        self:attack(self.m_AttackMode)
        self.m_Attacking = true
        self.AtkTick = self.m_pMobActor:getAge()
      end
    end
  end
end

function AILuaHippocampus:setMutexBits(iMutex)
  self.iMutex = iMutex
end

function AILuaHippocampus:getMutexBits()
  return self.iMutex
end

function AILuaHippocampus:canInterruptInteract()
  return false
end

function AILuaHippocampus:canInterruptedByInteract()
  return true
end

function AILuaHippocampus:getMotionType()
  return ATK_MELEE
end
