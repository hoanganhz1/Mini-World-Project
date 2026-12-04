AILuaShipProjectileAttack = {}
AILuaShipProjectileAttack.iMutex = 3
AILuaShipProjectileAttack.m_pMobActor = nil
AILuaShipProjectileAttack.m_TickNum = 4
AILuaShipProjectileAttack.m_TickCount = 0
AILuaShipProjectileAttack.m_bPriority = 0
AILuaShipProjectileAttack.m_isRunning = false
AILuaShipProjectileAttack.m_Dist = 0
AILuaShipProjectileAttack.m_Speed = 0
AILuaShipProjectileAttack.m_ProjectileId = 0
AILuaShipProjectileAttack.m_Power = 0
AILuaShipProjectileAttack.m_BuffId = 0
AILuaShipProjectileAttack.m_Count = 0
AILuaShipProjectileAttack.m_Attacking = 0
AILuaShipProjectileAttack.m_AttackType = false
AILuaShipProjectileAttack.m_LivingLocoMotion = nil

function AILuaShipProjectileAttack:new(pActor, bPriority, tickNum, type, dist, speed, projectileId, power, buffId, count)
  local newclass = {}
  setmetatable(newclass, self)
  self.__index = self
  newclass.m_pMobActor = pActor
  newclass.m_bPriority = bPriority
  newclass.m_isRunning = false
  newclass.m_TickNum = tickNum
  newclass.m_TickCount = 0
  newclass.m_AttackType = type
  newclass.m_Dist = dist
  newclass.AtkTick = 0
  newclass.m_Speed = speed
  newclass.m_ProjectileId = projectileId
  newclass.m_Power = power
  newclass.m_BuffId = buffId
  newclass.m_Count = count
  newclass.m_Attacking = 0
  newclass.m_DelayTick = 0
  newclass.m_LivingLocoMotion = tolua.cast(pActor:getLocoMotion(), "LivingLocoMotion")
  return newclass
end

function AILuaShipProjectileAttack:willRun()
  local target = ActorComponentCallModule(self.m_pMobActor, "ToAttackTargetComponent", "getTarget")
  if nil == target or target:isDead() or target:needClear() then
    return false
  end
  local targetpos = target:getLocoMotion():getPosition()
  if (self.m_pMobActor:getLocoMotion():getPosition() - targetpos):length() > self.m_pMobActor:getViewDist() + self.m_pMobActor:getLocoMotion().m_BoundSize / 2 then
    return false
  end
  return true
end

function AILuaShipProjectileAttack:continueRun()
  local target = ActorComponentCallModule(self.m_pMobActor, "ToAttackTargetComponent", "getTarget")
  if nil == target or target:isDead() or target:needClear() then
    return false
  end
  local targetpos = target:getLocoMotion():getPosition()
  if (self.m_pMobActor:getLocoMotion():getPosition() - targetpos):length() > self.m_pMobActor:getViewDist() + self.m_pMobActor:getLocoMotion().m_BoundSize / 2 then
    return false
  end
  return self.m_pMobActor:isInHomeDist(targetpos.x, targetpos.y, targetpos.z)
end

function AILuaShipProjectileAttack:isInterruptible()
  return true
end

function AILuaShipProjectileAttack:start()
end

function AILuaShipProjectileAttack:reset()
  self.m_Attacking = 0
  self.m_pMobActor:playAnim(0)
end

function AILuaShipProjectileAttack:update()
  local target = ActorComponentCallModule(self.m_pMobActor, "ToAttackTargetComponent", "getTarget")
  if target == nil then
    return
  end
  if self.m_AttackType then
    local dist = target:getLocoMotion():getPosition() - self.m_pMobActor:getLocoMotion():getPosition()
    if self.m_DelayTick <= 0 then
      self.m_DelayTick = 5
      if AIFunctionMgr:canSeeInAICache(self.m_pMobActor, target:getObjId()) and dist:length() >= self.m_Dist + self.m_pMobActor:getLocoMotion().m_BoundSize / 2 and self.m_pMobActor:getAttrib():getMoveSpeed() * self.m_Speed ~= 0 then
        self.m_pMobActor:getNavigator():tryMoveTo(target, self.m_Speed)
      end
    end
    self.m_DelayTick = self.m_DelayTick - 1
    local Ticks = self.m_pMobActor:getAge() - self.AtkTick
    if AIFunctionMgr:canSeeInAICache(self.m_pMobActor, target:getObjId()) then
      if 0 < self.m_Attacking then
        if Ticks > self.m_Attacking then
          self.AtkTick = self.m_pMobActor:getAge()
          self.m_Attacking = 0
          self.m_pMobActor:doProjectileAttack(target, self.m_ProjectileId, self.m_Power, self.m_BuffId, self.m_Count)
          self.m_pMobActor:getBody():stopAnimBySeqId(100105)
          self.m_pMobActor:playAnim(0)
        end
      elseif 30 <= Ticks and dist:length() <= self.m_Dist + self.m_pMobActor:getLocoMotion().m_BoundSize / 2 then
        self.AtkTick = self.m_pMobActor:getAge()
        self.m_pMobActor:getNavigator():clearPathEntity()
        self.m_Attacking = 8
        self.m_pMobActor:getBody():playAnimBySeqId(100105)
      end
    end
  else
    local locomotion = self.m_pMobActor:getLocoMotion()
    local pos = locomotion:getPosition()
    local dist = target:getLocoMotion():getPosition() - pos
    local targetYaw = math.deg(math.atan2(-dist.x, -dist.z))
    local targetPitch = (math.deg(-math.atan2(dist.y, math.sqrt(dist.x * dist.x + dist.z * dist.z))) + 360) % 360
    local yaw = (targetYaw - locomotion.m_RotateYaw + 360) % 360
    local Ticks = self.m_pMobActor:getAge() - self.AtkTick
    if 70 <= yaw and yaw < 110 or 250 <= yaw and yaw < 290 and (300 <= targetPitch or targetPitch <= 60) then
      if 0 < self.m_Attacking then
        if Ticks > self.m_Attacking then
          self.AtkTick = self.m_pMobActor:getAge()
          self.m_Attacking = 0
          self.m_pMobActor:doProjectileAttack(target, self.m_ProjectileId, self.m_Power, self.m_BuffId, self.m_Count)
          self.m_pMobActor:setBeHurtTarget(nil)
          self.m_pMobActor:getBody():stopAnimBySeqId(100922)
          self.m_pMobActor:playAnim(0)
        end
      elseif 30 <= Ticks then
        if dist:length() <= self.m_Dist + locomotion.m_BoundSize / 2 then
          self.AtkTick = self.m_pMobActor:getAge()
          self.m_Attacking = 7
          self.m_pMobActor:getBody():playAnimBySeqId(100922)
        end
      else
        local Yaw = math.rad(locomotion.m_RotateYaw)
        local offsetX = -math.sin(Yaw) * 1000
        local offsetZ = -math.cos(Yaw) * 1000
        local posA = WCoord()
        posA.x = pos.x + offsetX
        posA.y = pos.y
        posA.z = pos.z + offsetZ
        self.m_LivingLocoMotion:setTarget(posA, self.m_Speed)
      end
    elseif 0 <= yaw and yaw < 90 or 180 <= yaw and yaw < 270 then
      local Yaw = math.rad(locomotion.m_RotateYaw - 22)
      local offsetX = -math.sin(Yaw) * 1000
      local offsetZ = -math.cos(Yaw) * 1000
      local posA = WCoord()
      posA.x = pos.x + offsetX
      posA.y = pos.y
      posA.z = pos.z + offsetZ
      self.m_LivingLocoMotion:setTarget(posA, self.m_Speed)
    elseif 90 <= yaw and yaw < 180 or 270 <= yaw and yaw <= 360 then
      local Yaw = math.rad(locomotion.m_RotateYaw + 22)
      local offsetX = -math.sin(Yaw) * 1000
      local offsetZ = -math.cos(Yaw) * 1000
      local posA = WCoord()
      posA.x = pos.x + offsetX
      posA.y = pos.y
      posA.z = pos.z + offsetZ
      self.m_LivingLocoMotion:setTarget(posA, self.m_Speed)
    end
  end
end

function AILuaShipProjectileAttack:setMutexBits(iMutex)
  self.iMutex = iMutex
end

function AILuaShipProjectileAttack:getMutexBits()
  return self.iMutex
end

function AILuaShipProjectileAttack:canInterruptInteract()
  return false
end

function AILuaShipProjectileAttack:canInterruptedByInteract()
  return true
end

function AILuaShipProjectileAttack:getMotionType()
  return IDLE
end
